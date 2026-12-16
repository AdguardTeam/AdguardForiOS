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
import XCTest

class StringUtilsTest: XCTestCase {

    let correctDnsServers: [String] = ["8.8.8.8", "https://dns.google/dns-query", "tls://dns.google", "https://www.cloudflare.com/dns/", "https://dns.cloudflare.com/dns-query", "tls://1.1.1.1", "208.67.222.222", "sdns://AQAAAAAAAAAADjIwOC42Ny4yMjAuMjIwILc1EUAgbyJdPivYItf9aR6hwzzI1maNDL4Ev6vKQ_t5GzIuZG5zY3J5cHQtY2VydC5vcGVuZG5zLmNvbQ", "sdns://AQAAAAAAAAAADjIwOC42Ny4yMjAuMTIzILc1EUAgbyJdPivYItf9aR6hwzzI1maNDL4Ev6vKQ_t5GzIuZG5zY3J5cHQtY2VydC5vcGVuZG5zLmNvbQ", "149.112.112.112", "sdns://AQMAAAAAAAAADDkuOS45Ljk6ODQ0MyBnyEe4yHWM0SAkVUO-dWdG3zTfHYTAC4xHA2jfgh2GPhkyLmRuc2NyeXB0LWNlcnQucXVhZDkubmV0"]

    let incorrectDnsServers: [String] = ["уоатылрволаы", "tls://аолаоав.fje", "fыдджg", "sdns://AQAAAAAAAAAADjIwOC42Ny4yMjAuMjIwILc1EUAgbyJdPivYItf9aR6hwzzI1maNDL4Ev6vKQ_t5GzIuZG5zY3J5cHQtY2VydC5vcGVuZG5zLmNvаораоровооароровоаf", ""]

    func testCheckIfValidDnsServerForCorrectExamples() {
        for server in correctDnsServers {
            XCTAssertTrue(server.isValidUpstream())
        }
    }

    func testCheckIfValidDnsServerForIncorrectExamples() {
        for server in incorrectDnsServers {
            XCTAssertFalse(server.isValidUpstream())
        }
    }

    // MARK: - generateSubDomains tests

    func testGenerateSubDomainsWithNormalDomain(){
        let domain = "e6858.dscce9.akamaiedge.net"
        let subdomains = ["e6858.dscce9.akamaiedge.net",
                          "dscce9.akamaiedge.net",
                          "akamaiedge.net"]
        let subDomainsToCheck = String.generateSubDomains(from: domain)
        XCTAssertEqual(subdomains, subDomainsToCheck)
    }

    func testGenerateSubDomainsWithDotInTheEnd(){
        let domain = "e6858.dscce9.akamaiedge.net."
        let subdomains = ["e6858.dscce9.akamaiedge.net",
                          "dscce9.akamaiedge.net",
                          "akamaiedge.net"]
        let subDomainsToCheck = String.generateSubDomains(from: domain)
        XCTAssertEqual(subdomains, subDomainsToCheck)
    }

    func testGenerateSubDomainsWithEmptyDomain(){
        let domain = ""
        let subdomains: [String] = []
        let subDomainsToCheck = String.generateSubDomains(from: domain)
        XCTAssertEqual(subdomains, subDomainsToCheck)
    }

    func testDiscardPortFromIpAddress() {
        let testCases = ["2a10:50c0::bad1:ff:53": "2a10:50c0::bad1:ff:53",
                         "94.140.14.15:543": "94.140.14.15",
                         "77.88.8.8:3323": "77.88.8.8",
                         "2a10:50c0::1:ffhheu": "2a10:50c0::1:ffhheu",
                         "[2a10:50c0::bad1:ff]:53": "2a10:50c0::bad1:ff",
                         "tls://dns-unfiltered.adguard.com": "tls://dns-unfiltered.adguard.com",
                         "https://dns.adguard.com/dns-query": "https://dns.adguard.com/dns-query",
                         "sdns://AAAAAAAAAAAACTc3Ljg4LjguOA": "sdns://AAAAAAAAAAAACTc3Ljg4LjguOA"]

        for (testCase, result) in testCases {
            XCTAssertEqual(testCase.discardPortFromIpAddress(), result)
        }
    }

    func testSubstringAfter_1() {
        XCTAssertEqual("", "".substringAfter(":" as Character))
        XCTAssertEqual("", ":".substringAfter(":" as Character))
        XCTAssertEqual("foo", "foo".substringAfter(":" as Character))
        XCTAssertEqual("", "foo:".substringAfter(":" as Character))
        XCTAssertEqual("bar:qwerty:", "foo:bar:qwerty:".substringAfter(":" as Character ))
    }

    func testSubstringAfter_2() {
        XCTAssertEqual("", "".substringAfter(":"))
        XCTAssertEqual("", ":".substringAfter(":"))
        XCTAssertEqual("foo", "foo".substringAfter(":"))
        XCTAssertEqual("", "foo:".substringAfter(":"))
        XCTAssertEqual("bar:qwerty:", "foo:bar:qwerty:".substringAfter(":"))
        XCTAssertEqual("qwerty:", "foo:bar:qwerty:".substringAfter("foo:bar:"))
        XCTAssertEqual("", "foo:bar:qwerty:".substringAfter("foo:bar:qwerty:"))
        XCTAssertEqual(":", "foo:bar:qwerty:".substringAfter("bar:qwerty"))
        XCTAssertEqual("", "foo:bar:qwerty:".substringAfter("bar:qwerty:"))
    }

    func testSubstringAfter_3() {
        XCTAssertEqual("foo", "foo".substringAfter("T" as Character))
        XCTAssertEqual("foo", "foo".substringAfter("bar"))
        XCTAssertEqual("qwerty", "foo".substringAfter("bar", "qwerty"))
    }



    func testSubstringBeforeLast_1() {
        XCTAssertEqual("", "".substringBeforeLast(":" as Character))
        XCTAssertEqual("", ":".substringBeforeLast(":" as Character))
        XCTAssertEqual("foo", "foo".substringBeforeLast(":" as Character))
        XCTAssertEqual("foo", "foo:".substringBeforeLast(":" as Character))
        XCTAssertEqual("foo:bar:qwerty", "foo:bar:qwerty:".substringBeforeLast(":" as Character))
    }

    func testSubstringBeforeLast_2() {
        XCTAssertEqual("", "".substringBeforeLast(":"))
        XCTAssertEqual("", ":".substringBeforeLast(":"))
        XCTAssertEqual("foo", "foo".substringBeforeLast(":"))
        XCTAssertEqual("foo", "foo:".substringBeforeLast(":"))
        XCTAssertEqual("foo:bar:qwerty", "foo:bar:qwerty:".substringBeforeLast(":"))
        XCTAssertEqual("", "foo:bar:qwerty:".substringBeforeLast("foo:bar:"))
        XCTAssertEqual("foo:", "foo:bar:qwerty:".substringBeforeLast("bar:qwerty"))
        XCTAssertEqual("foo:", "foo:bar:qwerty:".substringBeforeLast("bar:qwerty:"))
        XCTAssertEqual("", "foo:bar:qwerty:".substringBeforeLast("foo:bar:qwerty:"))
    }

    func testSubstringBeforeLast_4() {
        XCTAssertEqual("foo", "foo".substringBeforeLast("T" as Character))
        XCTAssertEqual("foo", "foo".substringBeforeLast("bar"))
        XCTAssertEqual("qwerty", "foo".substringBeforeLast("bar", "qwerty"))
    }

    func testFromHtmlKeepsRequestedColorOnBoldText() {
        guard #available(iOS 13.0, *) else { return }

        let html = "We recommend disabling Connectivity Assist in <b>System settings → Wi-Fi → Connectivity Assist</b>"
        let color = UIColor(hexString: "4d4d4d")
        let styles: [UIUserInterfaceStyle] = [.dark, .light]

        for style in styles {
            let traits = UITraitCollection(userInterfaceStyle: style)
            var attributed: NSMutableAttributedString?
            traits.performAsCurrent {
                attributed = NSMutableAttributedString.fromHtml(html, fontSize: 16, color: color)
            }

            XCTAssertNotNil(attributed)
            guard let attributed = attributed else { continue }

            let fullRange = NSRange(location: 0, length: attributed.length)
            attributed.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
                let text = attributed.attributedSubstring(from: range).string
                guard text.contains(where: { !$0.isWhitespace }) else { return }

                let foreground = attributes[NSAttributedString.Key.foregroundColor] as? UIColor
                XCTAssertNotNil(foreground)
                guard let foreground = foreground else { return }

                let resolved = foreground.resolvedColor(with: traits)
                var red: CGFloat = 0
                var green: CGFloat = 0
                var blue: CGFloat = 0
                var alpha: CGFloat = 0
                XCTAssertTrue(resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
                XCTAssertEqual(red * 255, CGFloat(0x4d), accuracy: 2)
                XCTAssertEqual(green * 255, CGFloat(0x4d), accuracy: 2)
                XCTAssertEqual(blue * 255, CGFloat(0x4d), accuracy: 2)
            }
        }
    }

    // AG-59566: the app may render a message while the system is in dark mode and show it
    // after the system has switched to light mode. The attributed string must not pin the
    // dark-mode variant of the passed color — it must resolve per the viewing traits.
    func testFromHtmlKeepsColorReadableWhenRenderedInDarkAndViewedInLight() {
        guard #available(iOS 13.0, *) else { return }

        let html = "We recommend disabling Connectivity Assist in <b>System settings → Wi-Fi → Connectivity Assist</b>"
        let darkVariant = UIColor(hexString: "e4e4e4")
        let lightVariant = UIColor(hexString: "3d3d3d")
        let dynamicColor = UIColor { $0.userInterfaceStyle == .dark ? darkVariant : lightVariant }

        let renderTraits = UITraitCollection(userInterfaceStyle: .dark)
        var attributed: NSMutableAttributedString?
        renderTraits.performAsCurrent {
            attributed = NSMutableAttributedString.fromHtml(html, fontSize: 16, color: dynamicColor)
        }

        XCTAssertNotNil(attributed)
        guard let attributed = attributed else { return }

        let viewTraits = UITraitCollection(userInterfaceStyle: .light)
        let fullRange = NSRange(location: 0, length: attributed.length)
        attributed.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
            let text = attributed.attributedSubstring(from: range).string
            guard text.contains(where: { !$0.isWhitespace }) else { return }

            let foreground = attributes[NSAttributedString.Key.foregroundColor] as? UIColor
            XCTAssertNotNil(foreground)
            guard let foreground = foreground else { return }

            let resolved = foreground.resolvedColor(with: viewTraits)
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            XCTAssertTrue(resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
            XCTAssertEqual(red * 255, CGFloat(0x3d), accuracy: 2)
            XCTAssertEqual(green * 255, CGFloat(0x3d), accuracy: 2)
            XCTAssertEqual(blue * 255, CGFloat(0x3d), accuracy: 2)
        }
    }

    // Link runs keep the importer's link color and must not be repainted with the caller's color.
    func testFromHtmlKeepsLinkColorAndAttribute() {
        guard #available(iOS 13.0, *) else { return }

        let html = "Read this <a href=\"https://example.com\">note about the rule syntax</a>."
        let callerColor = UIColor(hexString: "ff0000")

        var attributed: NSMutableAttributedString?
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            attributed = NSMutableAttributedString.fromHtml(html, fontSize: 16, color: callerColor)
        }

        XCTAssertNotNil(attributed)
        guard let attributed = attributed else { return }

        let fullRange = NSRange(location: 0, length: attributed.length)
        var checkedLinkRun = false
        attributed.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
            let text = attributed.attributedSubstring(from: range).string
            guard text.contains(where: { !$0.isWhitespace }) else { return }

            let link = attributes[NSAttributedString.Key.link]
            if link != nil {
                checkedLinkRun = true
                // The link run must keep its own color, not the caller's red.
                let foreground = attributes[NSAttributedString.Key.foregroundColor] as? UIColor
                XCTAssertNotNil(foreground)
                let resolved = foreground?.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
                var red: CGFloat = 0
                var green: CGFloat = 0
                var blue: CGFloat = 0
                var alpha: CGFloat = 0
                if let resolved = resolved, resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
                    XCTAssertFalse(red > 0.9 && green < 0.1 && blue < 0.1, "Link run was repainted with the caller's color")
                }
            } else {
                // Plain text gets the caller's color.
                let foreground = attributes[NSAttributedString.Key.foregroundColor] as? UIColor
                XCTAssertNotNil(foreground)
            }
        }
        XCTAssertTrue(checkedLinkRun, "Expected a run with a link attribute")
    }
}
