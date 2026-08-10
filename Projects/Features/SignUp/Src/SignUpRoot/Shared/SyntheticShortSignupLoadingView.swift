import DSKit
import UIKit

final class SyntheticShortSignupLoadingView: UIView {
  private let indicator = UIActivityIndicatorView(style: .large)
  private let label = UILabel()

  init(message: String) {
    super.init(frame: .zero)

    backgroundColor = DSKitAsset.Color.neutral700.color.withAlphaComponent(0.92)
    accessibilityViewIsModal = true
    accessibilityLabel = message

    indicator.color = DSKitAsset.Color.primary500.color
    indicator.startAnimating()

    label.text = message
    label.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtH5M)
    label.textColor = DSKitAsset.Color.neutral50.color
    label.textAlignment = .center
    label.numberOfLines = 0
    label.adjustsFontForContentSizeCategory = true

    let stack = UIStackView(arrangedSubviews: [indicator, label])
    stack.axis = .vertical
    stack.alignment = .center
    stack.spacing = 16
    stack.translatesAutoresizingMaskIntoConstraints = false
    addSubview(stack)

    NSLayoutConstraint.activate([
      stack.centerXAnchor.constraint(equalTo: centerXAnchor),
      stack.centerYAnchor.constraint(equalTo: centerYAnchor),
      stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 28),
      stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -28)
    ])
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
}
