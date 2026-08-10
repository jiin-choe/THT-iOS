import Domain
import DSKit
import UIKit

final class CoarseRegionPickerViewController: TFBaseViewController {
  var onSelect: ((CoarseRegionOption) -> Void)?

  private let options: [CoarseRegionOption]
  private var visibleOptions: [CoarseRegionOption]
  private var selected: CoarseRegionOption?

  private let progressHeader: SignUpProgressHeader
  private let titleLabel = UILabel()
  private let descriptionLabel = UILabel()
  private let searchField = UISearchTextField()
  private let tableView = UITableView(frame: .zero, style: .plain)
  private let privacyLabel = UILabel()
  private let nextButton = UIButton(type: .system)

  init(
    options: [CoarseRegionOption],
    progress: CGFloat = ShortSignUpProgressStep.region.progress
  ) {
    self.options = options
    self.visibleOptions = options
    self.progressHeader = SignUpProgressHeader(progress: progress)
    self.progressHeader.setRequiredStep(.region)
    super.init()
  }

  override func makeUI() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color

    titleLabel.text = "주로 만나는 생활권을 선택해주세요."
    titleLabel.font = UIFontMetrics(forTextStyle: .largeTitle).scaledFont(for: .thtH1B)
    titleLabel.textColor = DSKitAsset.Color.neutral50.color
    titleLabel.numberOfLines = 0
    titleLabel.adjustsFontForContentSizeCategory = true

    descriptionLabel.text = "구 단위 지역만 저장하며 정확한 위치나 이동 경로는 수집하지 않습니다."
    descriptionLabel.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtSubTitle1R)
    descriptionLabel.textColor = DSKitAsset.Color.neutral300.color
    descriptionLabel.numberOfLines = 0
    descriptionLabel.adjustsFontForContentSizeCategory = true

    searchField.placeholder = "시·군·구 검색"
    searchField.textColor = DSKitAsset.Color.neutral50.color
    searchField.backgroundColor = DSKitAsset.Color.neutral600.color
    searchField.tintColor = DSKitAsset.Color.primary500.color
    searchField.layer.cornerRadius = 8
    searchField.clipsToBounds = true
    searchField.returnKeyType = .search
    searchField.autocorrectionType = .no
    searchField.accessibilityLabel = "생활권 검색"
    searchField.addTarget(self, action: #selector(searchChanged), for: .editingChanged)

    tableView.backgroundColor = .clear
    tableView.separatorColor = DSKitAsset.Color.neutral600.color
    tableView.rowHeight = 58
    tableView.keyboardDismissMode = .onDrag
    tableView.register(UITableViewCell.self, forCellReuseIdentifier: "region")
    tableView.dataSource = self
    tableView.delegate = self

    privacyLabel.text = "위치 권한 없이 직접 선택할 수 있어요. 미리보기 지역만 표시됩니다."
    privacyLabel.font = UIFontMetrics(forTextStyle: .footnote).scaledFont(for: .thtP1R)
    privacyLabel.textColor = DSKitAsset.Color.neutral400.color
    privacyLabel.numberOfLines = 0
    privacyLabel.adjustsFontForContentSizeCategory = true

    var configuration = UIButton.Configuration.filled()
    configuration.title = "다음"
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    configuration.cornerStyle = .small
    nextButton.configuration = configuration
    nextButton.titleLabel?.font = UIFontMetrics(forTextStyle: .headline).scaledFont(for: .thtSubTitle1B)
    nextButton.titleLabel?.adjustsFontForContentSizeCategory = true
    nextButton.isEnabled = false
    nextButton.alpha = 0.45
    nextButton.accessibilityLabel = "선택한 생활권으로 계속"
    nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)

    [progressHeader, titleLabel, descriptionLabel, searchField, tableView, privacyLabel, nextButton]
      .forEach {
        $0.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview($0)
      }

    let keyboardConstraint = nextButton.bottomAnchor.constraint(
      equalTo: view.keyboardLayoutGuide.topAnchor,
      constant: -16
    )
    keyboardConstraint.priority = .defaultHigh

    NSLayoutConstraint.activate([
      progressHeader.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
      progressHeader.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      progressHeader.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

      titleLabel.topAnchor.constraint(equalTo: progressHeader.bottomAnchor, constant: 36),
      titleLabel.leadingAnchor.constraint(equalTo: progressHeader.leadingAnchor),
      titleLabel.trailingAnchor.constraint(equalTo: progressHeader.trailingAnchor),

      descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
      descriptionLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
      descriptionLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

      searchField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 24),
      searchField.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
      searchField.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
      searchField.heightAnchor.constraint(equalToConstant: 52),

      tableView.topAnchor.constraint(equalTo: searchField.bottomAnchor, constant: 12),
      tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
      tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
      tableView.bottomAnchor.constraint(equalTo: privacyLabel.topAnchor, constant: -10),

      privacyLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
      privacyLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
      privacyLabel.bottomAnchor.constraint(equalTo: nextButton.topAnchor, constant: -14),

      nextButton.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
      nextButton.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
      nextButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 52),
      keyboardConstraint,
      nextButton.bottomAnchor.constraint(
        lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor,
        constant: -16
      )
    ])

#if DEBUG
    if ProcessInfo.processInfo.arguments.contains("--qa-coarse-region-selected"),
       let first = options.first {
      selected = first
      tableView.reloadData()
      updateContinueState()
    }
#endif
  }

  @objc private func searchChanged() {
    visibleOptions = CoarseRegionSelectionPolicy.filtered(
      options,
      query: searchField.text ?? ""
    )
    tableView.reloadData()
  }

  @objc private func nextTapped() {
    guard CoarseRegionSelectionPolicy.canContinue(selected: selected, options: options),
          let selected else { return }
    onSelect?(selected)
  }

  private func updateContinueState() {
    let enabled = CoarseRegionSelectionPolicy.canContinue(selected: selected, options: options)
    nextButton.isEnabled = enabled
    nextButton.alpha = enabled ? 1 : 0.45
  }
}

extension CoarseRegionPickerViewController: UITableViewDataSource, UITableViewDelegate {
  func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    visibleOptions.count
  }

  func tableView(
    _ tableView: UITableView,
    cellForRowAt indexPath: IndexPath
  ) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: "region", for: indexPath)
    guard visibleOptions.indices.contains(indexPath.row) else { return cell }
    let option = visibleOptions[indexPath.row]
    var content = cell.defaultContentConfiguration()
    content.text = option.address
    content.textProperties.font = UIFontMetrics(forTextStyle: .body).scaledFont(for: .thtH5M)
    content.textProperties.color = DSKitAsset.Color.neutral50.color
    cell.contentConfiguration = content
    cell.backgroundColor = .clear
    cell.tintColor = DSKitAsset.Color.primary500.color
    cell.accessoryType = option == selected ? .checkmark : .none
    cell.selectionStyle = .none
    cell.accessibilityLabel = option.address
    cell.accessibilityValue = option == selected ? "선택됨" : nil
    return cell
  }

  func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
    guard visibleOptions.indices.contains(indexPath.row) else { return }
    selected = visibleOptions[indexPath.row]
    tableView.reloadData()
    updateContinueState()
  }
}
