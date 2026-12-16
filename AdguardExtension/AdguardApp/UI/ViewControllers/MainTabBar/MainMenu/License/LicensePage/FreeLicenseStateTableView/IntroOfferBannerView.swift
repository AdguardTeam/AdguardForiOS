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

/// Banner that displays the backend promotion campaign texts when an introductory offer is available.
/// The layout follows the snack pattern from the VPN app (ConstructITIBB):
/// the leading icon and the trailing cross are laid out in line with the text block,
/// their glyph heights match the title line height instead of a fixed icon size.
/// Only the cross button is interactive, the rest of the banner is not clickable.
final class IntroOfferBannerView: UIView {

    /// Called when the user taps the cross button
    var crossTapped: (() -> Void)?

    // MARK: - Private properties

    private static let titleFont = UIFont.systemFont(ofSize: 16.0, weight: .semibold)

    private static let crossColor = UIColor(red: 0x7F / 255.0, green: 0x7F / 255.0, blue: 0x7F / 255.0, alpha: 1.0)

    private lazy var iconLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "🛍"
        label.font = Self.titleFont
        return label
    }()

    private lazy var titleLabel: ThemableLabel = {
        let label = ThemableLabel()
        label.font = Self.titleFont
        label.numberOfLines = 0
        // Prevents vertical squeezing: a squeezed multi-line label truncates its last line with an ellipsis
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        return label
    }()

    private lazy var messageLabel: ThemableLabel = {
        let label = ThemableLabel()
        label.font = UIFont.systemFont(ofSize: 14.0, weight: .regular)
        label.numberOfLines = 0
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.greyText = true
        return label
    }()

    private lazy var crossButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        // The repo's thin cross asset, template-rendered and tinted with the design gray
        button.setImage(UIImage(named: "cross"), for: .normal)
        button.tintColor = Self.crossColor
        button.contentEdgeInsets = UIEdgeInsets(top: 4.0, left: 4.0, bottom: 4.0, right: 4.0)
        button.addTarget(self, action: #selector(crossButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Public methods

    init() {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        layer.cornerRadius = 8.0
        layer.borderWidth = 1.0
        layer.borderColor = UIColor.AdGuardColor.lightGreen1.cgColor
        isHidden = true
        initializeConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("This initializer shouldn't be called")
    }

    func setTitle(_ title: String?) {
        titleLabel.text = title
    }

    func setMessage(_ message: String?) {
        messageLabel.text = message
    }

    func updateTheme(_ themeService: ThemeServiceProtocol) {
        backgroundColor = themeService.backgroundColor
        themeService.setupLabels([titleLabel, messageLabel])
        // Refreshed here so dynamically resolved colors update on theme changes
        layer.borderWidth = 1.0
        layer.borderColor = UIColor.AdGuardColor.lightGreen1.cgColor
    }

    // MARK: - Private methods

    private func initializeConstraints() {
        let textsStackView = UIStackView()
        textsStackView.translatesAutoresizingMaskIntoConstraints = false
        textsStackView.axis = .vertical
        textsStackView.spacing = 4.0
        textsStackView.alignment = .leading

        addSubview(iconLabel)
        addSubview(textsStackView)
        addSubview(crossButton)

        textsStackView.addArrangedSubview(titleLabel)
        textsStackView.addArrangedSubview(messageLabel)

        NSLayoutConstraint.activate([
            // The text block drives the banner height
            textsStackView.topAnchor.constraint(equalTo: topAnchor, constant: 12.0),
            textsStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12.0),

            // The leading icon is centered with the title line
            iconLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16.0),
            iconLabel.trailingAnchor.constraint(equalTo: textsStackView.leadingAnchor, constant: -8.0),
            iconLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),

            textsStackView.trailingAnchor.constraint(equalTo: crossButton.leadingAnchor, constant: -8.0),

            // The cross is aligned with the first text line, not vertically centered
            crossButton.topAnchor.constraint(equalTo: topAnchor, constant: 12.0),
            crossButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12.0)
        ])
    }

    @objc private func crossButtonTapped() {
        crossTapped?()
    }
}
