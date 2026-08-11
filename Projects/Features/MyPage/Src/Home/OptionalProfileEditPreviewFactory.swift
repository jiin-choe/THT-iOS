import Core
import Domain
import DSKit
import RxCocoa
import RxSwift
import UIKit

public enum OptionalProfileEditPreviewFactory {
  public static func make(step: String) -> UIViewController {
    OptionalProfileEditPreviewHostViewController(step: step)
  }
}

private final class OptionalProfileEditPreviewHostViewController: TFBaseViewController {
  private let step: String
  private var didPresentEditor = false

  private let profileTitleLabel = UILabel().then {
    $0.text = "프로필"
    $0.textColor = DSKitAsset.Color.neutral50.color
    $0.font = .preferredFont(forTextStyle: .title2)
    $0.adjustsFontForContentSizeCategory = true
  }

  private let previewLabel = UILabel().then {
    $0.text = "합성 미리보기 회원"
    $0.textColor = DSKitAsset.Color.neutral300.color
    $0.font = .preferredFont(forTextStyle: .body)
    $0.adjustsFontForContentSizeCategory = true
  }

  init(step: String) {
    self.step = step
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func makeUI() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color
    view.addSubviews(profileTitleLabel, previewLabel)

    profileTitleLabel.snp.makeConstraints {
      $0.top.equalTo(view.safeAreaLayoutGuide).offset(32)
      $0.leading.trailing.equalToSuperview().inset(24)
    }
    previewLabel.snp.makeConstraints {
      $0.top.equalTo(profileTitleLabel.snp.bottom).offset(12)
      $0.leading.trailing.equalTo(profileTitleLabel)
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard didPresentEditor == false else { return }
    didPresentEditor = true

    let viewModel = OptionalProfileEditPreviewViewModel()
    let editor = OptionalProfileSmokingPreviewViewController(viewModel: viewModel)
    let navigationController = UINavigationController(rootViewController: editor)
    navigationController.setNavigationBarHidden(true, animated: false)
    navigationController.modalPresentationStyle = .pageSheet

    if let sheet = navigationController.sheetPresentationController {
      sheet.prefersGrabberVisible = false
      sheet.preferredCornerRadius = 20
      let height: CGFloat = UIApplication.shared.preferredContentSizeCategory.isAccessibilityCategory
        ? 470
        : 355.adjustedH
      sheet.detents = [.custom(identifier: nil) { _ in height }]
    }

    viewModel.onDismiss = { [weak navigationController] in
      navigationController?.dismiss(animated: true)
    }

    present(navigationController, animated: false) { [weak editor] in
      guard self.step == "confirm", let editor else { return }
      OptionalProfileRemovalUX.presentConfirmation(from: editor) { }
    }
  }
}

private final class OptionalProfileSmokingPreviewViewController:
  TFBaseCollectionViewVC<OptionalProfileEditPreviewViewModel, TFSelectableCVCell>
{
  private let previewTitleLabel = UILabel.setH4TargetBold(
    text: "흡연 스타일을 선택해주세요.",
    target: "흡연"
  )

  override var titleLabel: UILabel {
    previewTitleLabel
  }
}

private final class OptionalProfileEditPreviewViewModel: CVViewModelType {
  struct Input: CVInputType {
    let selectedItem: Driver<Int>
    let btnTap: Signal<Void>

    init(selectedItem: Driver<Int>, btnTap: Signal<Void>) {
      self.selectedItem = selectedItem
      self.btnTap = btnTap
    }
  }

  struct Output: CVOutputType {
    typealias ModelType = Frequency
    typealias ItemVM = TFSimpleItemVM<Frequency>

    let items: Driver<[TFSimpleItemVM<Frequency>]>
    let isBtnEnabled: Driver<Bool>
  }

  var handler: BottomSheetHandler?
  var onDismiss: (() -> Void)?
  let isRemoveAvailable = true

  private let disposeBag = DisposeBag()
  private let initialValue = Frequency.none

  func transform(input: Input) -> Output {
    let values = Array(Frequency.allCases)
    let initialIndex = values.firstIndex(of: initialValue) ?? 0
    let selectedIndex = Driver.merge(.just(initialIndex), input.selectedItem)

    let items = selectedIndex.map { index in
      values.enumerated().map { itemIndex, value in
        TFSimpleItemVM(value: value, isSelected: itemIndex == index)
      }
    }
    let isBtnEnabled = selectedIndex.map { $0 != initialIndex }

    input.btnTap
      .withLatestFrom(isBtnEnabled)
      .filter { $0 }
      .emit(with: self) { owner, _ in owner.onDismiss?() }
      .disposed(by: disposeBag)

    return Output(items: items, isBtnEnabled: isBtnEnabled)
  }

  func removeValue() -> Completable {
    .empty()
  }

  func didRemoveValue() { }
}
