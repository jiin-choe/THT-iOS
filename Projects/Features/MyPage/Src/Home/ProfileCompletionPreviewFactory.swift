import DSKit
import UIKit

public enum ProfileCompletionPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let snapshot: ProfileCompletionCoachingSnapshot
    switch step {
    case "missing-photo":
      snapshot = .init(
        hasTrustPhoto: false,
        hasIntroduction: false,
        hasInterests: false,
        hasIdealTypes: false,
        hasHeight: false,
        hasSmoking: false,
        hasDrinking: false,
        hasReligion: false
      )
    case "complete":
      snapshot = .init(
        hasTrustPhoto: true,
        hasIntroduction: true,
        hasInterests: true,
        hasIdealTypes: true,
        hasHeight: true,
        hasSmoking: true,
        hasDrinking: true,
        hasReligion: true
      )
    case "lifestyle", "lifestyle-lower":
      snapshot = .init(
        hasTrustPhoto: true,
        hasIntroduction: true,
        hasInterests: true,
        hasIdealTypes: true,
        hasHeight: true,
        hasSmoking: false,
        hasDrinking: false,
        hasReligion: false
      )
    default:
      snapshot = .init(
        hasTrustPhoto: true,
        hasIntroduction: true,
        hasInterests: false,
        hasIdealTypes: false,
        hasHeight: false,
        hasSmoking: false,
        hasDrinking: false,
        hasReligion: false
      )
    }
    let coaching = ProfileCompletionCoachingPolicy.make(from: snapshot)
    return ProfileCompletionPreviewViewController(
      model: makeModel(snapshot: snapshot, coaching: coaching),
      step: step
    )
  }

  private static func makeModel(
    snapshot: ProfileCompletionCoachingSnapshot,
    coaching: ProfileCompletionCoaching
  ) -> PhotoHeaderModel {
    let syntheticImage = UIImage(systemName: "person.crop.square.fill")?
      .withTintColor(DSKitAsset.Color.primary500.color, renderingMode: .alwaysOriginal)
    return PhotoHeaderModel(
      dataSource: [
        PhotoHeaderCellViewModel(
          image: snapshot.hasTrustPhoto ? syntheticImage : nil,
          cellType: .required
        ),
        PhotoHeaderCellViewModel(cellType: .optional),
        PhotoHeaderCellViewModel(cellType: .optional)
      ],
      nickname: "미리보기 회원",
      profileScoreText: coaching.statusText,
      profileCoachingText: coaching.coachingText,
      nextActionText: coaching.actionText,
      nextAction: coaching.action,
      profileProgress: coaching.progress
    )
  }
}

private final class ProfileCompletionPreviewViewController: TFBaseViewController {
  private let model: PhotoHeaderModel
  private let step: String
  private let scrollView = UIScrollView()
  private let contentView = UIView()
  private let headerView = PhotoHeaderView()

  private let previewLabel: UILabel = {
    let label = UILabel()
    label.text = "합성 미리보기"
    label.textColor = DSKitAsset.Color.primary500.color
    label.font = .preferredFont(forTextStyle: .headline)
    label.adjustsFontForContentSizeCategory = true
    return label
  }()

  private let titleLabel: UILabel = {
    let label = UILabel()
    label.text = "선택 프로필은 가입 후에"
    label.textColor = DSKitAsset.Color.neutral50.color
    label.font = .preferredFont(forTextStyle: .title2)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    return label
  }()

  private let descriptionLabel: UILabel = {
    let label = UILabel()
    label.text = "가입을 막지 않으며, 작성한 정보만 투명하게 안내합니다."
    label.textColor = DSKitAsset.Color.neutral300.color
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    return label
  }()

  init(model: PhotoHeaderModel, step: String) {
    self.model = model
    self.step = step
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func makeUI() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color
    scrollView.alwaysBounceVertical = true
    view.addSubview(scrollView)
    scrollView.addSubview(contentView)
    contentView.addSubviews(previewLabel, titleLabel, descriptionLabel, headerView)

    scrollView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
    contentView.snp.makeConstraints {
      $0.edges.equalTo(scrollView.contentLayoutGuide)
      $0.width.equalTo(scrollView.frameLayoutGuide)
    }
    previewLabel.snp.makeConstraints {
      $0.top.equalToSuperview().offset(28)
      $0.leading.trailing.equalToSuperview().inset(24)
    }
    titleLabel.snp.makeConstraints {
      $0.top.equalTo(previewLabel.snp.bottom).offset(12)
      $0.leading.trailing.equalTo(previewLabel)
    }
    descriptionLabel.snp.makeConstraints {
      $0.top.equalTo(titleLabel.snp.bottom).offset(12)
      $0.leading.trailing.equalTo(previewLabel)
    }
    headerView.snp.makeConstraints {
      $0.top.equalTo(descriptionLabel.snp.bottom).offset(28)
      $0.leading.trailing.equalToSuperview().inset(24)
      $0.height.greaterThanOrEqualTo(380)
      $0.bottom.equalToSuperview().offset(-40)
    }
    headerView.bind(model: model)
  }

  override func navigationSetting() {
    super.navigationSetting()
    navigationItem.title = "프로필"
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard step == "lifestyle-lower" else { return }
    view.layoutIfNeeded()
    let target = headerView.convert(headerView.bounds, to: scrollView)
    scrollView.scrollRectToVisible(target, animated: false)
  }
}
