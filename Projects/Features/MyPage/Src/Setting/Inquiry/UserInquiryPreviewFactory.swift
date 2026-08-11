import UIKit

public enum UserInquiryPreviewFactory {
  public static func make(step: String) -> UIViewController {
    UserInquiryPreviewViewController(step: step)
  }
}

private final class UserInquiryPreviewViewController: UIViewController {
  private let step: String
  private let mainView = UserInquiryView()

  init(step: String) {
    self.step = step
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    view = mainView
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    configureFixture()
    bindLocalInteractions()
  }

  private func configureFixture() {
    let hasEmailReply = step == "reply"
      || step == "reply-lower"
      || step == "submitting-email"
      || step == "success-email"
    let hasContent = step != "initial"
    let content = hasContent ? "앱 이용 중 발생한 상황을 확인해주세요. 이 내용은 합성 문의 프리뷰입니다." : ""

    mainView.textView.text = content
    mainView.setContentCount(content.count)
    mainView.setEmailReplyEnabled(hasEmailReply)
    if hasEmailReply {
      mainView.emailField.text = "preview@example.test"
    }

    let isSubmitting = step == "submitting" || step == "submitting-email"
    mainView.setSubmitting(isSubmitting)
    mainView.nextBtn.isEnabled = hasContent && isSubmitting == false
    mainView.nextBtn.updateColors(status: hasContent && isSubmitting == false)

    if step == "success" || step == "success-email" {
      DispatchQueue.main.async { [weak self] in
        self?.mainView.showCompletion(emailReplyEnabled: hasEmailReply)
      }
    } else if step == "reply-lower" {
      DispatchQueue.main.async { [weak self] in
        self?.mainView.scrollEmailReplyIntoView()
      }
    }
  }

  private func bindLocalInteractions() {
    mainView.policyBtn.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        self.mainView.setEmailReplyEnabled(self.mainView.policyBtn.isSelected)
      },
      for: .valueChanged
    )

    mainView.nextBtn.addAction(
      UIAction { [weak self] _ in
        guard let self else { return }
        self.mainView.showCompletion(
          emailReplyEnabled: self.mainView.policyBtn.isSelected
        )
      },
      for: .touchUpInside
    )

    mainView.cardView.backBtn.addAction(
      UIAction { [weak self] _ in
        self?.mainView.cardView.isHidden = true
        self?.mainView.hiddenDimView()
      },
      for: .touchUpInside
    )
  }
}
