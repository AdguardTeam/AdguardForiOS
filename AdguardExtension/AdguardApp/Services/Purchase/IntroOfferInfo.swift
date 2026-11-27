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
import StoreKit

/// Describes an introductory offer of a subscription product.
/// Built from the StoreKit 1 `SKProduct.introductoryPrice` discount.
struct IntroOfferInfo {

    /// Mirrors `SKProductDiscount.PaymentMode`
    enum PaymentMode {
        case freeTrial
        case payAsYouGo
        case payUpFront
    }

    let paymentMode: PaymentMode
    let period: Period
    let numberOfPeriods: Int
    let price: String
    let productId: String
}

/// Builds `IntroOfferInfo` objects from StoreKit 1 discounts
enum IntroOfferInfoBuilder {

    /// Builds offer info from a product discount.
    /// Returns nil if the discount contains unknown values that can not be mapped.
    static func build(discount: SKProductDiscount, productId: String) -> IntroOfferInfo? {
        guard let paymentMode = paymentMode(from: discount.paymentMode) else {
            DDLogError("(IntroOfferInfoBuilder) unsupported payment mode, product \(productId)")
            return nil
        }

        // A real discount always has a subscription period, so a failed mapping means we can not display the offer
        let subscriptionPeriod = discount.subscriptionPeriod
        guard let period = period(
            fromUnit: subscriptionPeriod.unit,
            numberOfUnits: subscriptionPeriod.numberOfUnits
        ) else {
            DDLogError("(IntroOfferInfoBuilder) unsupported subscription period, product \(productId)")
            return nil
        }

        return IntroOfferInfo(
            paymentMode: paymentMode,
            period: period,
            numberOfPeriods: discount.numberOfPeriods,
            price: priceString(from: discount.price, locale: discount.priceLocale),
            productId: productId
        )
    }

    // MARK: - Mapping methods

    /// Maps `SKProductDiscount.PaymentMode` to `IntroOfferInfo.PaymentMode`.
    /// Returns nil for payment modes added by Apple in the future.
    static func paymentMode(from mode: SKProductDiscount.PaymentMode) -> IntroOfferInfo.PaymentMode? {
        switch mode {
        case .freeTrial:
            return .freeTrial
        case .payAsYouGo:
            return .payAsYouGo
        case .payUpFront:
            return .payUpFront
        @unknown default:
            DDLogError("(IntroOfferInfoBuilder) unknown payment mode \(mode.rawValue)")
            return nil
        }
    }

    /// Maps `SKProduct.PeriodUnit` to `Period`.
    /// Returns nil for period units added by Apple in the future or when numberOfUnits is not positive.
    /// Unlike `PurchaseService.getPeriod` it has no standard period fallback.
    static func period(fromUnit unit: SKProduct.PeriodUnit, numberOfUnits: Int) -> Period? {
        guard numberOfUnits > 0 else { return nil }

        let periodUnit: PurchasePeriod
        switch unit {
        case .day:
            periodUnit = .day
        case .week:
            periodUnit = .week
        case .month:
            periodUnit = .month
        case .year:
            periodUnit = .year
        @unknown default:
            DDLogError("(IntroOfferInfoBuilder) unknown period unit \(unit.rawValue)")
            return nil
        }

        return (unit: periodUnit, numberOfUnits: numberOfUnits)
    }

    /// Formats the discount price with its own locale
    static func priceString(from price: NSDecimalNumber, locale: Locale) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        return formatter.string(from: price) ?? ""
    }
}
