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

final class FreeLicenseStateTableViewModel: FreeLicenseStateTableViewModelProtocol {

    // MARK: - Public properties

    weak var tableView: FreeLicenseStateTableViewProtocol?
    weak var presentor: FreeLicenseStateTableViewPresentor?

    var selectedProductPrice: String? { selectedProduct?.price }

    var selectedProductPeriod: String? {
        if let product = selectedProduct {
            return getSubscriptionPeriodString(for: product)
        }
        return nil
    }

    var trialIsAvailable: Bool {
        // The label is hidden when the selected product has a paid intro offer.
        // It is not tied to the banner visibility, so it stays hidden after a banner dismissal.
        if offerDisplayState == .paidOffer { return false }

        if let selectedProduct = selectedProduct, selectedProduct.type != .lifetime {
            return selectedProduct.trialPeriod != nil
        }
        return false
    }

    var selectedProductIsSubscription: Bool {
        if let selectedProduct = selectedProduct {
            return selectedProduct.type != .lifetime
        }
        return true
    }

    /// The banner is not tied to the selected product: it is shown when any subscription product
    /// has an eligible PAID intro offer (pay up front or pay as you go), the backend has an active
    /// promotion campaign and the user has not dismissed the banner.
    /// A free trial alone must not show the banner.
    var introOfferBannerIsAvailable: Bool {
        guard !bannerDismissed, activePromotion != nil else { return false }

        let subscriptionProductIds = purchaseService.products
            .filter { $0.type == .subscription }
            .map { $0.productId }
        return subscriptionProductIds.contains { productId in
            guard let offer = purchaseService.introOffer(forProductId: productId) else { return false }
            return offer.paymentMode != .freeTrial
        }
    }

    var offerDisplayState: OfferDisplayState {
        guard
            let selectedProduct = selectedProduct,
            selectedProduct.type != .lifetime,
            let offer = purchaseService.introOffer(forProductId: selectedProduct.productId)
        else {
            return .none
        }
        return offer.paymentMode == .freeTrial ? .freeTrial : .paidOffer
    }

    // MARK: - Private properties

    private let purchaseService: PurchaseServiceProtocol
    private let productInfo: ADProductInfoProtocol
    private let promotionService: PromotionServiceProtocol

    private var purchaseObserver: NotificationToken?

    private var selectedProduct: Product?

    /// Set when the user dismisses the intro offer banner with the cross button.
    /// The banner stays hidden for the lifetime of this screen session.
    /// The view model is recreated on every License screen entry,
    /// so the dismissal is not remembered across screen entries.
    private var bannerDismissed = false

    /// Promotion campaign received from the backend. Its texts are displayed in the intro offer banner.
    private var promotion: PromotionCampaign?

    /// The campaign window is re-checked on every read, the campaign may expire while the screen is open
    private var activePromotion: PromotionCampaign? {
        guard let promotion = promotion, promotion.isActive(at: Date()) else { return nil }
        return promotion
    }

    // MARK: - Public methods

    init(
        purchaseService: PurchaseServiceProtocol,
        productInfo: ADProductInfoProtocol,
        promotionService: PromotionServiceProtocol
    ) {
        self.purchaseService = purchaseService
        self.productInfo = productInfo
        self.promotionService = promotionService
        selectedProduct = purchaseService.standardProduct

        purchaseObserver = NotificationCenter.default.observe(name: Notification.Name(PurchaseAssistant.kPurchaseServiceNotification), object: nil, queue: .main) { [weak self] note in
            if let info = note.userInfo {
                self?.processNotification(info: info)
                self?.presentor?.purchaseStatusChanged()
            }
        }

        fetchPromotion()
    }

    func selectProduct(with id: String) {
        let newProduct = purchaseService.products.first(where: { $0.productId == id })
        if newProduct?.productId != selectedProduct?.productId {
            selectedProduct = newProduct
            tableView?.updateSubscriptionInfo()
        }
    }

    func getSubscriptionsTermsText() -> NSAttributedString? {
        let stringKey = selectedProduct?.type == .some(.lifetime) ? "lifetime_purchase_description_format" : "purchase_description_format"
        let format = String.localizedString(stringKey)
        let privacy = UIApplication.shared.adguardUrl(action: "privacy", from: "license", buildVersion: productInfo.buildVersion())
        let eula = UIApplication.shared.adguardUrl(action: "eula", from: "license", buildVersion: productInfo.buildVersion())

        let htmlString = String(format: format, privacy, eula)
        guard
            let data = htmlString.data(using: .utf8),
            let attributedString = try? NSMutableAttributedString(
                data: data,
                options: [
                    NSAttributedString.DocumentReadingOptionKey.documentType: NSAttributedString.DocumentType.html,
                    .characterEncoding: NSNumber(value:String.Encoding.utf8.rawValue)
                ],
                documentAttributes: nil
            )
        else {
            return nil
        }
        return attributedString
    }

    func getTrialDescriptionText() -> String? {
        // A paid intro offer replaces the trial description with the offer summary
        if offerDisplayState == .paidOffer {
            return getOfferSummaryText()
        }

        guard
            let selectedProduct = selectedProduct,
            selectedProduct.type != .lifetime,
            let period = selectedProduct.trialPeriod
        else {
            return nil
        }

        let formatString: String
        switch period.unit {
        case .day:
            formatString = String.localizedString("trial_description_days")
        case .week:
            if period.numberOfUnits == 1 {
                formatString = String.localizedString("trial_description_days")
                return String.localizedStringWithFormat(formatString, 7)
            }
            formatString = String.localizedString("trial_description_weeks")
        case .month:
            formatString = String.localizedString("trial_description_months")
        case .year:
            formatString = String.localizedString("trial_description_years")
        }

        let resultString : String = String.localizedStringWithFormat(formatString, period.numberOfUnits)
        return resultString
    }

    /// The banner texts come from the backend promotion campaign, they do not depend on the offer data
    func getIntroOfferBannerTitle() -> String? {
        guard introOfferBannerIsAvailable else { return nil }

        return activePromotion?.title
    }

    func getIntroOfferBannerMessage() -> String? {
        guard introOfferBannerIsAvailable else { return nil }

        return activePromotion?.message
    }

    func getOfferSummaryText() -> String? {
        guard
            let selectedProduct = selectedProduct,
            let offer = purchaseService.introOffer(forProductId: selectedProduct.productId)
        else {
            return nil
        }

        return getIntroOfferSummaryText(for: offer)
    }

    /// Returns the standard and the offer price of the selected product when a paid intro offer is active.
    /// The attributed text is built by the displaying button, so its font is used at call time.
    func getSelectedProductOfferPrice() -> (standardPrice: String, offerPrice: String)? {
        guard
            let selectedProduct = selectedProduct,
            offerDisplayState == .paidOffer,
            let offer = purchaseService.introOffer(forProductId: selectedProduct.productId)
        else {
            return nil
        }

        return (standardPrice: selectedProduct.price, offerPrice: offer.price)
    }

    func productChoiceButtonTapped() {
        if purchaseService.products.isEmpty {
            presentor?.showError(title: nil, message: String.localizedString("upgrade_missing_purchase_message"))
            return
        }

        let options: [(String, String)] = purchaseService.products.map {
            let title = "\(getSubscriptionPeriodString(for: $0)) - \(getPickerPrice(for: $0))"
            return ($0.productId, title)
        }
        presentor?.showPurchaseOptions(options: options)
    }

    func subscribeButtonTapped() {
        tableView?.setLoading(true)
        if let product = selectedProduct {
            purchaseService.requestPurchase(productId: product.productId)
        }
    }

    func restorePurchaseButtonTapped() {
        tableView?.setLoading(true)
        purchaseService.requestRestore()
    }

    func introOfferBannerDismissed() {
        // The banner stays hidden for the current screen session, it is not remembered across screen entries
        bannerDismissed = true
        // The cell must be reconfigured and its height recalculated,
        // otherwise the subscribe button absorbs the space freed by the banner
        tableView?.updateSubscriptionInfo()
    }

    func getSubscriptionButtonText() -> String? {
        guard let selected = selectedProduct else { return nil }

        return getSubscriptionButtonText(for: selected)
    }

    // MARK: - Private methods

    /// Requests the promotion campaign in parallel with the intro offer eligibility flow.
    /// The service calls the completion on its own queue, so the result is applied on the main queue,
    /// and the banner is refreshed the same way as on the intro offer eligibility change.
    private func fetchPromotion() {
        guard !purchaseService.isProPurchased else {
            DDLogInfo("(FreeLicenseStateTableViewModel) Pro is purchased, skipping the promotion request")
            return
        }

        promotionService.fetchActivePromotion { [weak self] campaign in
            DispatchQueue.main.async {
                guard let self = self else { return }
                DDLogInfo("(FreeLicenseStateTableViewModel) promotion received: \(campaign?.name ?? "nil")")
                self.promotion = campaign
                self.tableView?.updateSubscriptionInfo()
            }
        }
    }

    /// Builds the offer summary text, e.g. "7 days free", "$2.99 for 1 month", "$0.99 per 1 month for 3 months"
    private func getIntroOfferSummaryText(for offer: IntroOfferInfo) -> String {
        let periodText = getLocalizedPeriodString(for: offer.period)

        switch offer.paymentMode {
        case .freeTrial:
            return String(format: String.localizedString("intro_offer_summary_free_trial_format"), periodText)
        case .payUpFront:
            let format = String.localizedString("intro_offer_summary_pay_up_front_format")
            return String(format: format, offer.price, periodText)
        case .payAsYouGo:
            let format = String.localizedString("intro_offer_summary_pay_as_you_go_format")
            return String(format: format, offer.price, periodText, offer.numberOfPeriods)
        }
    }

    /// Returns localized period text like "7 days", e.g. via DateComponentsFormatter
    private func getLocalizedPeriodString(for period: Period) -> String {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full

        var components = DateComponents()
        switch period.unit {
        case .day:
            components.day = period.numberOfUnits
        case .week:
            components.weekOfMonth = period.numberOfUnits
        case .month:
            components.month = period.numberOfUnits
        case .year:
            components.year = period.numberOfUnits
        }

        return formatter.string(from: components) ?? ""
    }

    /// The product picker shows the discounted price when the product has a paid intro offer.
    /// A free trial offer must not show the introductory "$0.00" price in the picker.
    private func getPickerPrice(for product: Product) -> String {
        if let offer = purchaseService.introOffer(forProductId: product.productId),
           offer.paymentMode != .freeTrial {
            return offer.price
        }
        return product.price
    }

    private func getSubscriptionPeriodString(for product: Product) -> String {
        if product.type == .lifetime {
            return String.localizedString("permanent_subscription_title")
        }

        guard let period = product.period else {
            return ""
        }

        switch period.unit {
        case .month: return String.localizedString("one_month_subscription_title")
        case .year: return String.localizedString("one_year_subscription_title")
        default: return ""
        }
    }

    private func getSubscriptionButtonText(for product: Product) -> String? {
        guard let period = product.period else { return nil }

        let periodPriceKey: String
        switch period.unit {
        case .month:
            periodPriceKey = "upgrade_button_subscription_price_month"
        case .year:
            periodPriceKey = "upgrade_button_subscription_price_year"
        default:
            return nil
        }

        // A paid intro offer replaces the trial text with the offer summary
        if offerDisplayState == .paidOffer, let summary = getOfferSummaryText() {
            let standardPrice = String(format: String.localizedString(periodPriceKey), product.price)
            let secondary = String(
                format: String.localizedString("intro_offer_button_secondary_format"),
                summary,
                standardPrice
            )
            return String.localizedString("intro_offer_button_title") + "\n" + secondary
        }

        let text = String.localizedString("upgrade_button_title")
        return String(format: text, String(format: String.localizedString(periodPriceKey), product.price))
    }

}

// MARK: - FreeLicenseStateTableViewModel + Notifications

extension FreeLicenseStateTableViewModel {

    private func processNotification(info: [AnyHashable: Any]) {
        let type = info[PurchaseAssistant.kPSNotificationTypeKey] as? String

        switch type {
        case PurchaseAssistant.kPSNotificationPurchaseSuccess:
            presentor?.showAlertAndDismiss(title: nil, message: String.localizedString("purchase_success_message"))
        case PurchaseAssistant.kPSNotificationPurchaseFailure:
            tableView?.setLoading(false)
            presentor?.showError(title: nil, message: String.localizedString("purchase_failure_message"))
        case PurchaseAssistant.kPSNotificationRestorePurchaseSuccess:
            presentor?.showAlertAndDismiss(title: nil, message: String.localizedString("restore_success_message"))
        case PurchaseAssistant.kPSNotificationRestorePurchaseNothingToRestore:
            tableView?.setLoading(false)
            presentor?.showError(title: nil, message: String.localizedString("nothing_to_restore_message"))
        case PurchaseAssistant.kPSNotificationRestorePurchaseFailure:
            tableView?.setLoading(false)
            presentor?.showError(title: nil, message: String.localizedString("restore_purchases_failure_message"))
        case PurchaseAssistant.kPSNotificationReadyToPurchase:
            selectedProduct = purchaseService.standardProduct
            tableView?.updateSubscriptionInfo()
            tableView?.setLoading(false)
        case PurchaseAssistant.kPSNotificationIntroOfferEligibilityChanged:
            // The user selection must be preserved, only the intro offer data is updated
            tableView?.updateSubscriptionInfo()
        case PurchaseAssistant.kPSNotificationCanceled:
            tableView?.setLoading(false)
        default:
            break
        }
    }
}
