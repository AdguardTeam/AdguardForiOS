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

/// Promotion campaign received from the backend and validated by `PromotionCampaignFactory`.
/// The campaign texts are displayed in the intro offer banner on the purchase screen.
struct PromotionCampaign: Equatable {
    /// Campaign identifier, used only for logging
    let name: String?
    let title: String
    let message: String
    let startDate: Date
    let endDate: Date

    /// Returns true when the date is inside the campaign window.
    /// The start date is inclusive, the end date is exclusive.
    /// Must be checked on every read, the campaign may expire while the screen is open.
    func isActive(at date: Date) -> Bool {
        return startDate <= date && date < endDate
    }
}

/// Validates the backend payload and builds `PromotionCampaign` objects
enum PromotionCampaignFactory {

    /// Returns nil when the payload is invalid:
    /// title or description is blank or one of the campaign window bounds is missing
    static func make(from dto: ActivePromotionDTO) -> PromotionCampaign? {
        let title = dto.title?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let message = dto.description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        guard !title.isEmpty, !message.isEmpty else {
            DDLogWarn("(PromotionCampaignFactory) campaign \(dto.name ?? "nil") has blank title or description")
            return nil
        }

        guard let startTimeMillis = dto.startTimeMillis, let endTimeMillis = dto.endTimeMillis else {
            DDLogWarn("(PromotionCampaignFactory) campaign \(dto.name ?? "nil") has no start or end time")
            return nil
        }

        return PromotionCampaign(
            name: dto.name,
            title: title,
            message: message,
            startDate: date(fromMillis: startTimeMillis),
            endDate: date(fromMillis: endTimeMillis)
        )
    }

    private static func date(fromMillis millis: Int64) -> Date {
        return Date(timeIntervalSince1970: TimeInterval(millis) / 1000.0)
    }
}
