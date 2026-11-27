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

/// Offer summary, strike-through price and subscribe button texts
class OfferTextsViewModelTests: LicenseViewModelTestsBase {

    // MARK: - Offer summary

    func testOfferSummaryTextIsNilWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        XCTAssertNil(model.getOfferSummaryText())
    }

    func testOfferSummaryTextWithFreeTrialOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.freeTrial)
        XCTAssertEqual(model.getOfferSummaryText(), "7 days free")
    }

    func testOfferSummaryTextWithPayUpFrontOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertEqual(model.getOfferSummaryText(), "$0.99 for 1 month")
    }

    func testOfferSummaryTextWithPayAsYouGoOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = IntroOfferInfo(
            paymentMode: .payAsYouGo,
            period: (unit: .month, numberOfUnits: 1),
            numberOfPeriods: 3,
            price: "$0.99",
            productId: Self.annualProductID
        )
        XCTAssertEqual(model.getOfferSummaryText(), "$0.99 per 1 month for 3 periods")
    }

    // MARK: - Strike-through price

    func testSelectedProductOfferPriceIsNilWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        XCTAssertNil(model.getSelectedProductOfferPrice())
    }

    func testSelectedProductOfferPriceIsNilWithFreeTrialOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.freeTrial)
        XCTAssertNil(model.getSelectedProductOfferPrice())
    }

    func testSelectedProductOfferPriceWithPaidOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        let offerPrice = model.getSelectedProductOfferPrice()
        XCTAssertEqual(offerPrice?.standardPrice, "$29.99")
        XCTAssertEqual(offerPrice?.offerPrice, "$0.99")
    }

    // MARK: - Subscribe button text

    func testSubscriptionButtonTextWithPaidOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()
        XCTAssertEqual(model.getSubscriptionButtonText(), "Subscribe\n$0.99 for 1 month, then $29.99/year")
    }

    func testSubscriptionButtonTextWithFreeTrialOfferKeepsTrialText() {
        purchaseService.standardProduct = makeAnnualProduct()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.freeTrial)
        XCTAssertEqual(model.getSubscriptionButtonText(), "Try for free\n7 days free, then $29.99/year")
    }

    func testSubscriptionButtonTextWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        XCTAssertEqual(model.getSubscriptionButtonText(), "Try for free\n7 days free, then $29.99/year")
    }
}
