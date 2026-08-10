import Core
import DSKit
import Domain
import UIKit

final class AlarmSettingCell: UITableViewCell {
  private let titleLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .headline)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral50.color
    return label
  }()

  private let descriptionLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .subheadline)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let alarmSwitch: UISwitch = {
    let alarmSwitch = UISwitch()
    alarmSwitch.onTintColor = DSKitAsset.Color.primary500.color
    return alarmSwitch
  }()

  private lazy var textStack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
  private var type: ServiceAlarmType?
  private var onToggle: ((ServiceAlarmType) -> Void)?

  override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
    super.init(style: style, reuseIdentifier: reuseIdentifier)
    makeUI()
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private func makeUI() {
    selectionStyle = .none
    backgroundColor = DSKitAsset.Color.neutral600.color
    contentView.backgroundColor = DSKitAsset.Color.neutral600.color

    textStack.axis = .vertical
    textStack.alignment = .fill
    textStack.spacing = 4

    contentView.addSubviews(textStack, alarmSwitch)

    textStack.snp.makeConstraints {
      $0.top.bottom.equalToSuperview().inset(16)
      $0.leading.equalToSuperview().inset(18)
      $0.trailing.lessThanOrEqualTo(alarmSwitch.snp.leading).offset(-16)
    }

    alarmSwitch.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.trailing.equalToSuperview().inset(18)
    }

    alarmSwitch.addAction(UIAction { [weak self] _ in
      guard let self, let type else { return }
      onToggle?(type)
    }, for: .valueChanged)
  }

  override func prepareForReuse() {
    super.prepareForReuse()
    type = nil
    onToggle = nil
    titleLabel.text = nil
    descriptionLabel.text = nil
    alarmSwitch.isOn = false
    setInteractionEnabled(true)
  }

  func configure(
    _ viewModel: AlarmSettingCellViewModel,
    isInteractionEnabled: Bool,
    onToggle: @escaping (ServiceAlarmType) -> Void
  ) {
    type = viewModel.type
    self.onToggle = onToggle
    titleLabel.text = viewModel.title
    descriptionLabel.text = viewModel.secondaryTitle
    alarmSwitch.isOn = viewModel.isOn
    alarmSwitch.accessibilityLabel = viewModel.title
    setInteractionEnabled(isInteractionEnabled)
  }

  func setInteractionEnabled(_ isEnabled: Bool) {
    alarmSwitch.isEnabled = isEnabled
    contentView.alpha = isEnabled ? 1 : 0.55
  }
}
