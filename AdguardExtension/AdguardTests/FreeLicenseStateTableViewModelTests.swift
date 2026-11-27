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

import XCTest

// NOTE: these tests rely on the en localization present in the test host app
// and on the en locale of the test environment for the period texts
class LicenseViewModelTestsBase: XCTestCase {

    let purchaseService = PurchaseServiceMock()
    let productInfo = ProductInfoMock()

    lazy var model: FreeLicenseStateTableViewModel = {
        return FreeLicenseStateTableViewModel(purchaseService: purchaseService, productInfo: productInfo)
    }()

    override func setUp() {
        super.setUp()
        purchaseService.standardProduct = nil
        purchaseService.products = []
        purchaseService.introOffers = [:]
    }

    // MARK: - Helpers

    static let annualProductID = "com.adguard.annual"
    static let monthlyProductID = "com.adguard.monthly"

    func makeAnnualProduct() -> Product {
        return (
            type: .subscription,
            price: "$29.99",
            period: (unit: .year, numberOfUnits: 1),
            trialPeriod: nil,
            productId: Self.annualProductID
        )
    }

    func makeMonthlyProduct() -> Product {
        return (
            type: .subscription,
            price: "$1.99",
            period: (unit: .month, numberOfUnits: 1),
            trialPeriod: (unit: .day, numberOfUnits: 7),
            productId: Self.monthlyProductID
        )
    }

    func makeLifetimeProduct() -> Product {
        return (
            type: .lifetime,
            price: "$49.99",
            period: nil,
            trialPeriod: nil,
            productId: "com.adguard.lifetimePurchase"
        )
    }

    func makeProductWithTrialPeriod() -> Product {
        return (
            type: .subscription,
            price: "$29.99",
            period: (unit: .year, numberOfUnits: 1),
            trialPeriod: (unit: .day, numberOfUnits: 7),
            productId: Self.annualProductID
        )
    }

    func makeOffer(_ paymentMode: IntroOfferInfo.PaymentMode) -> IntroOfferInfo {
        return IntroOfferInfo(
            paymentMode: paymentMode,
            period: (unit: .day, numberOfUnits: 7),
            numberOfPeriods: 3,
            price: "$0.99",
            productId: Self.annualProductID
        )
    }

    func makePaidOffer() -> IntroOfferInfo {
        return IntroOfferInfo(
            paymentMode: .payUpFront,
            period: (unit: .month, numberOfUnits: 1),
            numberOfPeriods: 1,
            price: "$0.99",
            productId: Self.annualProductID
        )
    }

    func setSubscriptionProducts() {
        purchaseService.products = [makeAnnualProduct(), makeMonthlyProduct()]
    }
}

/// Offer display state, banner presence and trial label behavior
class FreeLicenseStateTableViewModelTests: LicenseViewModelTestsBase {

    // MARK: - offerDisplayState

    func testOfferDisplayStateIsNoneWithoutSelectedProduct() {
        XCTAssertEqual(model.offerDisplayState, .none)
    }

    func testOfferDisplayStateIsNoneWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        XCTAssertEqual(model.offerDisplayState, .none)
    }

    func testOfferDisplayStateIsFreeTrialWithFreeTrialOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.freeTrial)
        XCTAssertEqual(model.offerDisplayState, .freeTrial)
    }

    func testOfferDisplayStateIsPaidOfferWithPayUpFrontOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.payUpFront)
        XCTAssertEqual(model.offerDisplayState, .paidOffer)
    }

    func testOfferDisplayStateIsPaidOfferWithPayAsYouGoOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.payAsYouGo)
        XCTAssertEqual(model.offerDisplayState, .paidOffer)
    }

    func testOfferDisplayStateIsNoneForLifetimeProduct() {
        purchaseService.standardProduct = makeLifetimeProduct()
        XCTAssertEqual(model.offerDisplayState, .none)
    }

    // MARK: - Banner presence (selection-independent)

    func testBannerIsNotAvailableWithoutAnyOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        XCTAssertFalse(model.introOfferBannerIsAvailable)
    }

    func testBannerIsAvailableWithPaidOfferOnSelectedProduct() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertTrue(model.introOfferBannerIsAvailable)
    }

    func testBannerIsAvailableWithMonthlySelectedAndPaidOfferOnAnnual() {
        // The banner is not tied to the selected product
        purchaseService.standardProduct = makeMonthlyProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertTrue(model.introOfferBannerIsAvailable)
    }

    func testBannerIsAvailableWithLifetimeSelectedAndPaidOfferOnSubscription() {
        purchaseService.standardProduct = makeLifetimeProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertTrue(model.introOfferBannerIsAvailable)
    }

    func testBannerIsNotAvailableWithoutSubscriptionProducts() {
        purchaseService.standardProduct = makeLifetimeProduct()
        purchaseService.products = [makeLifetimeProduct()]
        XCTAssertFalse(model.introOfferBannerIsAvailable)
    }

    func testBannerIsNotAvailableForFreeTrialOnlyOffers() {
        // A free trial alone must not show the banner,
        // but the trial label and button logic stay intact for the selected product
        purchaseService.standardProduct = makeMonthlyProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.monthlyProductID] = makeOffer(.freeTrial)

        XCTAssertFalse(model.introOfferBannerIsAvailable)
        XCTAssertEqual(model.offerDisplayState, .freeTrial)
        XCTAssertTrue(model.trialIsAvailable)
    }

    func testBannerIsAvailableWithPaidOfferAmongTrialOffers() {
        // A paid offer on any subscription product wins over trial-only offers
        purchaseService.standardProduct = makeMonthlyProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.monthlyProductID] = makeOffer(.freeTrial)
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        XCTAssertTrue(model.introOfferBannerIsAvailable)
    }

    func testBannerTitleIsNilWhenOnlyFreeTrialOffers() {
        purchaseService.standardProduct = makeMonthlyProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.monthlyProductID] = makeOffer(.freeTrial)

        XCTAssertNil(model.getIntroOfferBannerTitle())
    }

    // MARK: - Banner texts

    func testIntroOfferBannerTitleIsNilWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        XCTAssertNil(model.getIntroOfferBannerTitle())
    }

    func testIntroOfferBannerTitleWithPaidOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertEqual(model.getIntroOfferBannerTitle(), "Black Friday 2026")
    }

    func testIntroOfferBannerMessageIsNilWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        XCTAssertNil(model.getIntroOfferBannerMessage())
    }

    func testIntroOfferBannerMessageIsFixedCreative() {
        // The banner content does not depend on the offer data
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.payUpFront)
        XCTAssertEqual(model.getIntroOfferBannerMessage(), "50% off the first year! For annual subscriptions")
    }

    // MARK: - Banner dismissal

    func testBannerDismissalHidesOfferForTheScreenSession() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        XCTAssertTrue(model.introOfferBannerIsAvailable)

        model.introOfferBannerDismissed()
        XCTAssertFalse(model.introOfferBannerIsAvailable)

        // The dismissal is not reset by a product change
        model.selectProduct(with: Self.monthlyProductID)
        XCTAssertFalse(model.introOfferBannerIsAvailable)
    }

    func testBannerDismissalIsNotResetByEligibilityChange() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        model.introOfferBannerDismissed()
        XCTAssertFalse(model.introOfferBannerIsAvailable)

        let typeKey = PurchaseAssistant.kPSNotificationTypeKey
        let eligibilityChanged = PurchaseAssistant.kPSNotificationIntroOfferEligibilityChanged
        NotificationCenter.default.post(
            name: Notification.Name(PurchaseAssistant.kPurchaseServiceNotification),
            object: nil,
            userInfo: [typeKey: eligibilityChanged]
        )
        XCTAssertFalse(model.introOfferBannerIsAvailable)
    }

    func testBannerDismissalIsNotRememberedAcrossScreenEntries() {
        // The view model is recreated on every License screen entry,
        // so a new instance shows the banner again
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        model.introOfferBannerDismissed()
        XCTAssertFalse(model.introOfferBannerIsAvailable)

        let newScreenModel = FreeLicenseStateTableViewModel(purchaseService: purchaseService, productInfo: productInfo)
        XCTAssertTrue(newScreenModel.introOfferBannerIsAvailable)
    }

    // MARK: - Trial label (selected-product based, decoupled from the banner)

    func testTrialLabelHiddenForSelectedProductWithPaidOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        XCTAssertFalse(model.trialIsAvailable)
    }

    func testTrialLabelStaysHiddenAfterBannerDismissalForPaidOffer() {
        // The label must not return where the dismissed banner was
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        model.introOfferBannerDismissed()
        XCTAssertFalse(model.introOfferBannerIsAvailable)
        XCTAssertFalse(model.trialIsAvailable)
    }

    func testTrialLabelShownForMonthlyWithoutOfferWhileBannerVisible() {
        // Monthly has no offer, the banner is shown for the annual paid offer,
        // but the label follows the selected monthly product
        purchaseService.standardProduct = makeMonthlyProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        XCTAssertTrue(model.introOfferBannerIsAvailable)
        XCTAssertTrue(model.trialIsAvailable)
        XCTAssertNotNil(model.getTrialDescriptionText())
    }

    func testTrialLabelHiddenForLifetimeProduct() {
        purchaseService.standardProduct = makeLifetimeProduct()
        XCTAssertFalse(model.trialIsAvailable)
    }

    func testTrialLabelDoesNotReturnAfterSwitchingSelectionAwayAndBack() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        // Yearly: label hidden
        XCTAssertFalse(model.trialIsAvailable)

        // Monthly: label visible
        model.selectProduct(with: Self.monthlyProductID)
        XCTAssertTrue(model.trialIsAvailable)

        // Back to yearly: label hidden again
        model.selectProduct(with: Self.annualProductID)
        XCTAssertFalse(model.trialIsAvailable)
    }

    func testTrialDescriptionTextWithPaidOfferShowsOfferSummary() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertEqual(model.getTrialDescriptionText(), "$0.99 for 1 month")
    }
}
