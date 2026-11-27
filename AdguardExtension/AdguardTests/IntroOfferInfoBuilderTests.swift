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
import StoreKit

// NOTE: SKProductDiscount and SKProductSubscriptionPeriod can not be instantiated
// in unit tests (their properties are readonly and they have no public initializers),
// so the builder is tested through its mapping methods over raw values.
class IntroOfferInfoBuilderTests: XCTestCase {

    // MARK: - Payment mode mapping

    func testPaymentModeMapping() {
        XCTAssertEqual(IntroOfferInfoBuilder.paymentMode(from: .payAsYouGo), .payAsYouGo)
        XCTAssertEqual(IntroOfferInfoBuilder.paymentMode(from: .payUpFront), .payUpFront)
        XCTAssertEqual(IntroOfferInfoBuilder.paymentMode(from: .freeTrial), .freeTrial)
    }

    // MARK: - Period mapping

    func testPeriodMapping() {
        let day = IntroOfferInfoBuilder.period(fromUnit: .day, numberOfUnits: 7)
        XCTAssertEqual(day?.unit, .day)
        XCTAssertEqual(day?.numberOfUnits, 7)

        let week = IntroOfferInfoBuilder.period(fromUnit: .week, numberOfUnits: 2)
        XCTAssertEqual(week?.unit, .week)
        XCTAssertEqual(week?.numberOfUnits, 2)

        let month = IntroOfferInfoBuilder.period(fromUnit: .month, numberOfUnits: 3)
        XCTAssertEqual(month?.unit, .month)
        XCTAssertEqual(month?.numberOfUnits, 3)

        let year = IntroOfferInfoBuilder.period(fromUnit: .year, numberOfUnits: 1)
        XCTAssertEqual(year?.unit, .year)
        XCTAssertEqual(year?.numberOfUnits, 1)
    }

    func testNonPositiveNumberOfUnitsReturnsNil() {
        XCTAssertNil(IntroOfferInfoBuilder.period(fromUnit: .day, numberOfUnits: 0))
        XCTAssertNil(IntroOfferInfoBuilder.period(fromUnit: .day, numberOfUnits: -1))
    }

    // MARK: - Price formatting

    func testPriceFormatting() {
        let locale = Locale(identifier: "en_US")
        let price = IntroOfferInfoBuilder.priceString(from: NSDecimalNumber(value: 2.99), locale: locale)
        XCTAssertEqual(price, "$2.99")
    }

    func testPriceFormattingOfZeroPrice() {
        let locale = Locale(identifier: "en_US")
        let price = IntroOfferInfoBuilder.priceString(from: NSDecimalNumber(value: 0), locale: locale)
        XCTAssertEqual(price, "$0.00")
    }

}
