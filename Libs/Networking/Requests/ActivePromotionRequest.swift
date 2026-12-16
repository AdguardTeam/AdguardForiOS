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

/// Object that generates the URL request for fetching the active promotion campaign
/// from the AdGuard mobile backend
final class ActivePromotionRequest: RequestProtocol {
    private static let BACKEND_DOMAIN = "https://mobile-api.adguard.org"
    private static let API_URL = "/api/1.0/promotions/active"

    private static let APP_ID_PARAM = "app_id"
    private static let APP_NAME_PARAM = "app_name"
    private static let APP_VERSION_PARAM = "app_version"
    private static let LOCALE_PARAM = "locale"

    let appId: String
    let appName: String
    let appVersion: String
    let locale: String

    /// All parameters are required by the backend, it responds with 400 otherwise
    init(appId: String, appName: String, appVersion: String, locale: String) {
        self.appId = appId
        self.appName = appName
        self.appVersion = appVersion
        self.locale = locale
    }

    /// GET request to the AdGuard backend
    var urlRequest: URLRequest? {
        guard var components = URLComponents(string: Self.BACKEND_DOMAIN + Self.API_URL) else {
            DDLogError("(ActivePromotionRequest) - Wrong URL")
            return nil
        }

        components.queryItems = [
            URLQueryItem(name: Self.APP_ID_PARAM, value: appId),
            URLQueryItem(name: Self.APP_NAME_PARAM, value: appName),
            URLQueryItem(name: Self.APP_VERSION_PARAM, value: appVersion),
            URLQueryItem(name: Self.LOCALE_PARAM, value: locale),
        ]

        guard let url = components.url else {
            DDLogError("(ActivePromotionRequest) - Request missing")
            return nil
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        return request
    }
}
