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

/// Regression guard for the intro offer banner layout of the product choice cell.
/// The cell width is fixed, so the container width is 320 - 2 * 16 (iPhone side margins) = 288.
class LicenseProductChoiceCellLayoutTests: XCTestCase {

    private var cell: LicenseProductChoiceCell!

    override func setUp() {
        super.setUp()
        cell = LicenseProductChoiceCell(style: .default, reuseIdentifier: "layout-test")
        cell.frame = CGRect(x: 0.0, y: 0.0, width: 320.0, height: 600.0)
        cell.layoutIfNeeded()
    }

    // MARK: - Private helpers

    private var bannerView: IntroOfferBannerView {
        return cell.contentView.subviews.compactMap { $0 as? IntroOfferBannerView }.first!
    }

    private var licenseProductButton: LicenseProductButton {
        return cell.contentView.subviews.compactMap { $0 as? LicenseProductButton }.first!
    }

    private var subscribeButton: RoundRectButton {
        return cell.contentView.subviews.compactMap { $0 as? RoundRectButton }.first!
    }

    private func applyOfferState() {
        cell.setTrialAvailability(false)
        cell.setIntroOfferAvailability(true)
        cell.setLicenseProductOfferPrice("Yearly", standardPrice: "$29.99", offerPrice: "$2.99")
        cell.setProductButtonTitle("Subscribe\n$2.99 per 1 month for 3 months, then $29.99/year")
        cell.layoutIfNeeded()
    }

    // MARK: - Banner dismissal

    func testBannerDismissalDoesNotChangeButtonWidths() {
        applyOfferState()

        let banner = bannerView
        let dropdown = licenseProductButton
        let subscribe = subscribeButton

        // The banner is laid out above the dropdown and pushes the content down
        XCTAssertFalse(banner.isHidden)
        XCTAssertEqual(banner.frame.width, 288.0, accuracy: 0.5)
        XCTAssertGreaterThan(banner.frame.height, 0.0)
        XCTAssertEqual(dropdown.frame.width, 288.0, accuracy: 0.5)
        XCTAssertEqual(subscribe.frame.width, 288.0, accuracy: 0.5)
        XCTAssertGreaterThanOrEqual(dropdown.frame.minY, banner.frame.maxY)

        let dropdownWidth = dropdown.frame.width
        let subscribeWidth = subscribe.frame.width
        let dropdownMinY = dropdown.frame.minY

        // Dismiss the banner
        cell.setIntroOfferAvailability(false)
        cell.layoutIfNeeded()

        XCTAssertTrue(banner.isHidden)

        // The buttons keep their width — the banner dismissal must not stretch anything
        XCTAssertEqual(dropdown.frame.width, dropdownWidth, accuracy: 0.5)
        XCTAssertEqual(subscribe.frame.width, subscribeWidth, accuracy: 0.5)

        // The dropdown moves up together with the hidden banner anchor chain
        XCTAssertLessThan(dropdown.frame.minY, dropdownMinY)

        // Everything stays inside the cell
        XCTAssertLessThanOrEqual(subscribe.frame.maxY, cell.contentView.bounds.maxY)
        XCTAssertLessThanOrEqual(dropdown.frame.maxY, subscribe.frame.minY)
    }

    // MARK: - Size class changes

    func testSizeClassChangesWhileBannerVisibleKeepLayoutConsistent() {
        applyOfferState()

        // Compact <-> regular size class changes must not break the banner layout
        cell.usesCompactLayout = true
        cell.layoutIfNeeded()

        var banner = bannerView
        var dropdown = licenseProductButton
        var subscribe = subscribeButton
        XCTAssertGreaterThanOrEqual(dropdown.frame.minY, banner.frame.maxY)
        XCTAssertEqual(dropdown.frame.width, 288.0, accuracy: 0.5)
        XCTAssertEqual(subscribe.frame.width, 288.0, accuracy: 0.5)

        cell.usesCompactLayout = false
        cell.layoutIfNeeded()

        banner = bannerView
        dropdown = licenseProductButton
        subscribe = subscribeButton
        XCTAssertGreaterThanOrEqual(dropdown.frame.minY, banner.frame.maxY)
        XCTAssertEqual(dropdown.frame.width, 288.0, accuracy: 0.5)
        XCTAssertEqual(subscribe.frame.width, 288.0, accuracy: 0.5)
    }

    // MARK: - Trial label combinations

    func testTrialLabelBelowVisibleBannerDoesNotOverlapBanner() {
        // The trial label is below the banner, the dropdown is below the trial label
        cell.setIntroOfferAvailability(true)
        cell.setTrialAvailability(true)
        cell.layoutIfNeeded()

        var banner = bannerView
        var trialLabel = cell.contentView.subviews.compactMap { $0 as? ThemableLabel }.first!
        var dropdown = licenseProductButton
        XCTAssertGreaterThanOrEqual(trialLabel.frame.minY, banner.frame.maxY)
        XCTAssertGreaterThanOrEqual(dropdown.frame.minY, trialLabel.frame.maxY)
        XCTAssertEqual(dropdown.frame.width, 288.0, accuracy: 0.5)

        // The label must stay below the banner across size class changes
        cell.usesCompactLayout = true
        cell.layoutIfNeeded()

        banner = bannerView
        trialLabel = cell.contentView.subviews.compactMap { $0 as? ThemableLabel }.first!
        dropdown = licenseProductButton
        XCTAssertGreaterThanOrEqual(trialLabel.frame.minY, banner.frame.maxY)
        XCTAssertGreaterThanOrEqual(dropdown.frame.minY, trialLabel.frame.maxY)
        XCTAssertEqual(dropdown.frame.width, 288.0, accuracy: 0.5)
    }
}
