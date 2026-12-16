//
// This file is part of Adguard for iOS (https://github.com/AdguardTeam/AdguardForiOS).
// Copyright © Adguard Software Limited. All rights reserved.
//
// Adguard for iOS is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Adguard for iOS is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Adguard for iOS. If not, see <http://www.gnu.org/licenses/>.
//

import Foundation

/// Fetches the active promotion campaign from the backend.
/// The last successful answer (a campaign or no campaign) is cached in memory for `cacheTTL`,
/// failures are not cached so the next request retries.
/// All the work is performed on the serial `workingQueue`, the completion is called on it too.
final class PromotionService: PromotionServiceProtocol {

    // MARK: - Private properties

    /// Lifetime of the cached successful answer
    private static let cacheTTL: TimeInterval = 10 * 60

    /// Cached successful answer. `campaign` is nil when the backend has no valid campaign.
    private struct CacheEntry {
        let campaign: PromotionCampaign?
        let date: Date
    }

    /// Cached successful answer. Must be accessed only on `workingQueue`.
    private var cache: CacheEntry?

    private let workingQueue = DispatchQueue(label: "AdGuardApp.PromotionServiceQueue")

    private let requestSender: RequestSenderProtocol
    private let keychain: KeychainServiceProtocol
    private let productInfo: ADProductInfoProtocol

    // MARK: - Init

    init(requestSender: RequestSenderProtocol, keychain: KeychainServiceProtocol, productInfo: ADProductInfoProtocol) {
        self.requestSender = requestSender
        self.keychain = keychain
        self.productInfo = productInfo
    }

    // MARK: - Public methods

    func fetchActivePromotion(completion: @escaping (PromotionCampaign?) -> Void) {
        workingQueue.async { [weak self] in
            guard let self = self else { return }

            if let entry = self.cache, self.isValid(entry) {
                DDLogInfo("(PromotionService) using cached answer, campaign: \(entry.campaign?.name ?? "nil")")
                self.deliver(entry.campaign, completion: completion)
                return
            }

            guard let appId = self.keychain.appId else {
                DDLogError("(PromotionService) can not obtain appId, skipping the request")
                self.deliver(nil, completion: completion)
                return
            }

            guard let appVersion = self.productInfo.version() else {
                DDLogError("(PromotionService) can not obtain app version, skipping the request")
                self.deliver(nil, completion: completion)
                return
            }

            let appName = LoginService.APP_NAME_VALUE
            let locale = PromotionLocale.current()
            DDLogInfo("(PromotionService) requesting active promotion, app: \(appName), version: \(appVersion), locale: \(locale)")

            let config = RequestFactory.activePromotionConfig(appId: appId, appName: appName, appVersion: appVersion, locale: locale)
            self.requestSender.send(requestConfig: config) { [weak self] result in
                // The result comes on the URLSession queue, the cache is accessed only on the working queue
                self?.workingQueue.async { [weak self] in
                    guard let self = self else { return }

                    switch result {
                    case .success(let response):
                        let campaign = self.makeCampaign(from: response)
                        self.cache = CacheEntry(campaign: campaign, date: Date())
                        self.deliver(campaign, completion: completion)
                    case .failure(let error):
                        // Failures are not cached, the next request retries
                        DDLogError("(PromotionService) failed to fetch active promotion: \(error)")
                        self.deliver(nil, completion: completion)
                    }
                }
            }
        }
    }

    // MARK: - Private methods

    private func makeCampaign(from response: ActivePromotionResponse) -> PromotionCampaign? {
        switch response {
        case .noCampaign:
            DDLogInfo("(PromotionService) there is no active promotion")
            return nil
        case .campaign(let dto):
            guard let campaign = PromotionCampaignFactory.make(from: dto) else {
                DDLogWarn("(PromotionService) received invalid promotion \(dto.name ?? "nil"), treating as no campaign")
                return nil
            }
            DDLogInfo("(PromotionService) received promotion \(campaign.name ?? "nil")")
            return campaign
        }
    }

    private func isValid(_ entry: CacheEntry) -> Bool {
        let age = Date().timeIntervalSince(entry.date)
        // A negative age means the device clock was moved back, the entry is considered stale
        return age >= 0 && age < Self.cacheTTL
    }

    /// Delivers the campaign only if it is active at the moment of delivery.
    /// Must be called on `workingQueue`.
    private func deliver(_ campaign: PromotionCampaign?, completion: (PromotionCampaign?) -> Void) {
        let activeCampaign = campaign.flatMap { $0.isActive(at: Date()) ? $0 : nil }
        completion(activeCampaign)
    }
}

// MARK: - PromotionLocale

/// Builds the `locale` parameter of the promotion request
enum PromotionLocale {

    /// Locale of the app UI language with the region, e.g. "ru-RU"
    static func current() -> String {
        return make(
            preferredLocalization: Bundle.main.preferredLocalizations.first,
            regionCode: Locale.current.regionCode
        )
    }

    /// Builds a BCP-47 locale from the app localization and the device region.
    /// The localization is kept as is when it already has a region subtag (e.g. "pt-BR"),
    /// otherwise the region code is appended when available (e.g. "ru" + "RU" -> "ru-RU").
    private static func make(preferredLocalization: String?, regionCode: String?) -> String {
        var localization = (preferredLocalization ?? "").trimmingCharacters(in: .whitespaces)
        if localization.isEmpty || localization == "Base" {
            localization = "en"
        }
        localization = localization.replacingOccurrences(of: "_", with: "-")

        if hasRegionSubtag(localization) {
            return localization
        }

        guard let regionCode = regionCode?.trimmingCharacters(in: .whitespaces), !regionCode.isEmpty else {
            return localization
        }
        return "\(localization)-\(regionCode.uppercased())"
    }

    /// A region subtag is 2 letters or 3 digits following the language and the optional script subtag
    private static func hasRegionSubtag(_ tag: String) -> Bool {
        let subtags = tag.split(separator: "-").dropFirst()
        return subtags.contains { subtag in
            let isAlphaRegion = subtag.count == 2 && subtag.allSatisfy { $0.isASCII && $0.isLetter }
            let isNumericRegion = subtag.count == 3 && subtag.allSatisfy { $0.isASCII && $0.isNumber }
            return isAlphaRegion || isNumericRegion
        }
    }
}
