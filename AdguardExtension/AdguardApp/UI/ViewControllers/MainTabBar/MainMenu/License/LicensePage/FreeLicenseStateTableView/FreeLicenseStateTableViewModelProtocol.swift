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

/// This protocol is needed to ask `LicensePageViewController` to perform actions
protocol FreeLicenseStateTableViewPresentor: AnyObject {
    func showError(title: String?, message: String?)
    func showPurchaseOptions(options: [(id: String, title: String)])
    func showAlertAndDismiss(title: String?, message: String?)
    func purchaseStatusChanged()
}

/// What the license page displays for the selected product:
/// a paid intro offer, a free trial intro offer or nothing
enum OfferDisplayState {
    case paidOffer
    case freeTrial
    case none
}

protocol FreeLicenseStateTableViewModelProtocol: LicenseProductChoiceCellDelegate {
    var tableView: FreeLicenseStateTableViewProtocol? { get set }
    var presentor: FreeLicenseStateTableViewPresentor? { get set }

    var selectedProductPrice: String? { get }
    var selectedProductPeriod: String? { get }
    var trialIsAvailable: Bool { get }
    var selectedProductIsSubscription: Bool { get }
    var introOfferBannerIsAvailable: Bool { get }
    var offerDisplayState: OfferDisplayState { get }

    func selectProduct(with id: String)
    func getSubscriptionsTermsText() -> NSAttributedString?
    func getTrialDescriptionText() -> String?
    func getIntroOfferBannerTitle() -> String?
    func getIntroOfferBannerMessage() -> String?
    func getOfferSummaryText() -> String?
    func getSelectedProductOfferPrice() -> (standardPrice: String, offerPrice: String)?
    func getSubscriptionButtonText() -> String?
}
