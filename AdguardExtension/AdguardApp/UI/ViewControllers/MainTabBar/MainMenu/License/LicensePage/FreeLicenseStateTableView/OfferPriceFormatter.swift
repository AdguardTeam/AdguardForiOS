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

import UIKit

/// Builds the attributed price text displayed in `LicenseProductButton`
/// when a paid intro offer is active.
/// The standard price is shown struck through and the offer price is shown next to it.
/// The text color is not set, so the theming of the displaying label applies.
enum OfferPriceFormatter {

    /// Returns the standard price struck through followed by the offer price, e.g. "$69.99 $49.99".
    /// The standard price uses the regular traits of the passed font and the offer price
    /// the semibold system font of the same size, so they follow the label font at call time.
    /// Pass nil to use the default 16pt system font.
    static func offerPriceString(standardPrice: String, offerPrice: String, font: UIFont? = nil) -> NSAttributedString {
        let baseFont = font ?? UIFont.systemFont(ofSize: 16.0, weight: .regular)

        let standardDescriptor = baseFont.fontDescriptor.withSymbolicTraits([]) ?? baseFont.fontDescriptor
        let standardFont = UIFont(descriptor: standardDescriptor, size: baseFont.pointSize)

        let offerFont = UIFont.systemFont(ofSize: baseFont.pointSize, weight: .semibold)

        let attributedString = NSMutableAttributedString(
            string: standardPrice,
            attributes: [
                .font: standardFont,
                .strikethroughStyle: NSUnderlineStyle.single.rawValue
            ]
        )
        attributedString.append(NSAttributedString(string: " "))
        attributedString.append(
            NSAttributedString(
                string: offerPrice,
                attributes: [.font: offerFont]
            )
        )
        return attributedString
    }
}
