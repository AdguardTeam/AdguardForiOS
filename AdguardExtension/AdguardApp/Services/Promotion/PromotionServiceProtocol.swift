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

/// Service that provides the active promotion campaign from the AdGuard backend
protocol PromotionServiceProtocol {

    /// Fetches the active promotion campaign.
    /// The completion is called with nil when there is no campaign,
    /// the campaign is outside its time window or the request failed.
    /// The completion is called on the internal serial queue of the service, NOT on the main queue:
    /// the caller must switch to the main queue itself to update the UI.
    func fetchActivePromotion(completion: @escaping (PromotionCampaign?) -> Void)
}
