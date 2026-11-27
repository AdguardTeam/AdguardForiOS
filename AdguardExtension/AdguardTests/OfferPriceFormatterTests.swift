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

class OfferPriceFormatterTests: XCTestCase {

    // MARK: - Offer price formatting

    func testOfferPriceStringContent() {
        let price = OfferPriceFormatter.offerPriceString(standardPrice: "$29.99", offerPrice: "$0.99")
        XCTAssertEqual(price.string, "$29.99 $0.99")
    }

    func testOfferPriceStringStrikethroughOnlyOnStandardPrice() {
        let price = OfferPriceFormatter.offerPriceString(standardPrice: "$29.99", offerPrice: "$0.99")

        let standardRange = (price.string as NSString).range(of: "$29.99")
        let offerRange = (price.string as NSString).range(of: "$0.99")

        let standardStrikethrough = price.attribute(
            .strikethroughStyle,
            at: standardRange.location,
            effectiveRange: nil
        ) as? Int
        let offerStrikethrough = price.attribute(
            .strikethroughStyle,
            at: offerRange.location,
            effectiveRange: nil
        ) as? Int

        XCTAssertEqual(standardStrikethrough, NSUnderlineStyle.single.rawValue)
        XCTAssertNil(offerStrikethrough)
    }

    func testOfferPriceStringDefaultFonts() {
        let price = OfferPriceFormatter.offerPriceString(standardPrice: "$29.99", offerPrice: "$0.99")

        let standardRange = (price.string as NSString).range(of: "$29.99")
        let offerRange = (price.string as NSString).range(of: "$0.99")

        let standardFont = price.attribute(.font, at: standardRange.location, effectiveRange: nil) as? UIFont
        let offerFont = price.attribute(.font, at: offerRange.location, effectiveRange: nil) as? UIFont

        XCTAssertEqual(standardFont?.pointSize, 16.0)
        XCTAssertFalse(standardFont!.fontDescriptor.symbolicTraits.contains(.traitBold))

        XCTAssertEqual(offerFont, UIFont.systemFont(ofSize: 16.0, weight: .semibold))
    }

    func testOfferPriceStringFontsDerivedFromInputFont() {
        let font = UIFont.systemFont(ofSize: 24.0, weight: .regular)
        let price = OfferPriceFormatter.offerPriceString(standardPrice: "$29.99", offerPrice: "$0.99", font: font)

        let standardRange = (price.string as NSString).range(of: "$29.99")
        let offerRange = (price.string as NSString).range(of: "$0.99")

        let standardFont = price.attribute(.font, at: standardRange.location, effectiveRange: nil) as? UIFont
        let offerFont = price.attribute(.font, at: offerRange.location, effectiveRange: nil) as? UIFont

        XCTAssertEqual(standardFont?.pointSize, 24.0)
        XCTAssertFalse(standardFont!.fontDescriptor.symbolicTraits.contains(.traitBold))

        XCTAssertEqual(offerFont, UIFont.systemFont(ofSize: 24.0, weight: .semibold))
    }

    func testOfferPriceStringHasNoForegroundColor() {
        // The text color must be applied by the displaying themable label
        let price = OfferPriceFormatter.offerPriceString(standardPrice: "$29.99", offerPrice: "$0.99")
        let fullRange = NSRange(location: 0, length: price.length)
        XCTAssertNil(price.attribute(.foregroundColor, at: 0, longestEffectiveRange: nil, in: fullRange))
    }
}
