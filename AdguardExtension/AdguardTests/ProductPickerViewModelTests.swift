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

/// Captures the purchase options the view model asks the presentor to show
private final class PresentorMock: FreeLicenseStateTableViewPresentor {
    var shownOptions: [(id: String, title: String)] = []

    func showError(title: String?, message: String?) {}
    func purchaseStatusChanged() {}

    func showPurchaseOptions(options: [(id: String, title: String)]) {
        shownOptions = options
    }

    func showAlertAndDismiss(title: String?, message: String?) {}
}

/// Product picker option titles must show the discounted price for paid intro offers
class ProductPickerViewModelTests: LicenseViewModelTestsBase {

    func testPickerShowsOfferPriceForProductWithPayUpFrontOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makePaidOffer()

        let presentor = PresentorMock()
        model.presentor = presentor
        model.productChoiceButtonTapped()

        let annualOption = presentor.shownOptions.first { $0.id == Self.annualProductID }
        XCTAssertEqual(annualOption?.title, "Yearly - $0.99")

        let monthlyOption = presentor.shownOptions.first { $0.id == Self.monthlyProductID }
        XCTAssertEqual(monthlyOption?.title, "Monthly - $1.99")
    }

    func testPickerShowsOfferPriceForProductWithPayAsYouGoOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = IntroOfferInfo(
            paymentMode: .payAsYouGo,
            period: (unit: .month, numberOfUnits: 1),
            numberOfPeriods: 3,
            price: "$2.99",
            productId: Self.annualProductID
        )

        let presentor = PresentorMock()
        model.presentor = presentor
        model.productChoiceButtonTapped()

        let annualOption = presentor.shownOptions.first { $0.id == Self.annualProductID }
        XCTAssertEqual(annualOption?.title, "Yearly - $2.99")
    }

    func testPickerShowsStandardPriceForProductWithFreeTrialOffer() {
        // A free trial must not show the introductory "$0.00" price in the picker
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()
        purchaseService.introOffers[Self.annualProductID] = makeOffer(.freeTrial)

        let presentor = PresentorMock()
        model.presentor = presentor
        model.productChoiceButtonTapped()

        let annualOption = presentor.shownOptions.first { $0.id == Self.annualProductID }
        XCTAssertEqual(annualOption?.title, "Yearly - $29.99")
    }

    func testPickerShowsStandardPriceForProductWithoutOffer() {
        purchaseService.standardProduct = makeAnnualProduct()
        setSubscriptionProducts()

        let presentor = PresentorMock()
        model.presentor = presentor
        model.productChoiceButtonTapped()

        let annualOption = presentor.shownOptions.first { $0.id == Self.annualProductID }
        XCTAssertEqual(annualOption?.title, "Yearly - $29.99")
    }
}
