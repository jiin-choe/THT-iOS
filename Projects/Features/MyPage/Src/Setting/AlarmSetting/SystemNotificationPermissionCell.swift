import DSKit
import UIKit

final class SystemNotificationPermissionCell: UITableViewCell {
  private let symbolView: UIImageView = {
    let view = UIImageView(image: UIImage(systemName: "bell.badge"))
    view.contentMode = .scaleAspectFit
    view.tintColor = DSKitAsset.Color.primary500.color
    view.setContentHuggingPriority(.required, for: .horizontal)
    return view
  }()

  private let titleLabel: UILabel = {
    let label = UILabel()
    label.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
      for: .systemFont(ofSize: 17, weight: .semibold),
      maximumPointSize: 34
    )
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral50.color
    return label
  }()

  private let bodyLabel: UILabel = {
    let label = UILabel()
    label.font = UIFontMetrics(forTextStyle: .subheadline).scaledFont(
      for: .systemFont(ofSize: 15),
      maximumPointSize: 30
    )
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let actionButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
      var attributes = attributes
      attributes.font = UIFontMetrics(forTextStyle: .headline).scaledFont(
        for: .systemFont(ofSize: 17, weight: .semibold),
        maximumPointSize: 28
      )
      return attributes
    }
    button.configuration = configuration
    return button
  }()

  private var onAction: (() -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    selectionStyle = .none
    backgroundColor = DSKitAsset.Color.neutral600.color

    let textStack = UIStackView(arrangedSubviews: [titleLabel, bodyLabel])
    textStack.axis = .vertical
    textStack.spacing = 6

    let header = UIStackView(arrangedSubviews: [symbolView, textStack])
    header.axis = .horizontal
    header.alignment = .top
    header.spacing = 12

    let contentStack = UIStackView(arrangedSubviews: [header, actionButton])
    contentStack.axis = .vertical
    contentStack.spacing = 16

    contentView.addSubview(contentStack)
    contentStack.snp.makeConstraints {
      $0.edges.equalToSuperview().inset(18)
    }
    symbolView.snp.makeConstraints {
      $0.width.height.equalTo(28)
    }
    actionButton.snp.makeConstraints {
      $0.height.greaterThanOrEqualTo(48)
    }

    actionButton.addAction(UIAction { [weak self] _ in
      self?.onAction?()
    }, for: .touchUpInside)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    onAction = nil
  }

  func configure(
    state: SystemNotificationPermissionState,
    onAction: @escaping () -> Void
  ) {
    let presentation = SystemNotificationPermissionPolicy.presentation(for: state)
    titleLabel.text = presentation.title
    bodyLabel.text = presentation.body
    actionButton.configuration?.title = presentation.actionTitle
    actionButton.isHidden = presentation.actionTitle == nil
    actionButton.isEnabled = state != .checking
    self.onAction = onAction
  }
}
