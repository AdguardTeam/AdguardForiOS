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

/// Active promotion campaign JSON returned by the backend.
/// All fields are optional, the payload is validated by the consumer.
struct ActivePromotionDTO: Decodable, Equatable {

    /// Call to action of the campaign. Not used on iOS, purchases are made via StoreKit.
    struct CTA: Decodable, Equatable {
        let buttonText: String?
        let buttonUrl: String?

        enum CodingKeys: String, CodingKey {
            case buttonText = "button_text"
            case buttonUrl = "button_url"
        }
    }

    let name: String?
    let coupon: String?
    let locale: String?
    let title: String?
    let description: String?
    let cta: CTA?
    let startTimeMillis: Int64?
    let endTimeMillis: Int64?

    enum CodingKeys: String, CodingKey {
        case name
        case coupon
        case locale
        case title
        case description
        case cta
        case startTimeMillis = "start_time_millis"
        case endTimeMillis = "end_time_millis"
    }
}

/// Result of the active promotion request
enum ActivePromotionResponse: Equatable {
    /// HTTP 200 with a decodable body. The payload is not validated yet.
    case campaign(ActivePromotionDTO)
    /// HTTP 204, there is no active campaign
    case noCampaign
}

/// Parser of the active promotion response.
/// Returns nil (request failure) for any status except 200 and 204 or for an undecodable 200 body.
final class ActivePromotionParser: ParserProtocol {
    typealias Model = ActivePromotionResponse

    func parse(data: Data, response: URLResponse?) -> Model? {
        guard let response = response as? HTTPURLResponse else {
            DDLogError("(ActivePromotionParser) - parse; Response is nil")
            return nil
        }

        switch response.statusCode {
        case 200:
            do {
                let dto = try JSONDecoder().decode(ActivePromotionDTO.self, from: data)
                return .campaign(dto)
            } catch {
                DDLogError("(ActivePromotionParser) - parse; Serialization error: \(error)")
                return nil
            }
        case 204:
            return .noCampaign
        default:
            DDLogError("(ActivePromotionParser) - parse; Response status code is \(response.statusCode)")
            return nil
        }
    }
}
