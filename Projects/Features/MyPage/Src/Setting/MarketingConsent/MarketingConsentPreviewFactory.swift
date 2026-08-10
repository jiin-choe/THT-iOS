import Domain
import RxSwift
import UIKit

public enum MarketingConsentPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let validAgreement = AgreementElement(
      name: MarketingConsentDocument.agreementName,
      subject: "마케팅 정보 수신 동의",
      isRequired: false,
      description: "새로운 만남과 이벤트 소식을 선택적으로 받아볼 수 있어요.",
      detailLink: "https://legal.example.test/marketing/preview-2026-08-10.1",
      documentVersion: "preview-2026-08-10.1",
      locale: "ko-KR",
      effectiveAt: "2026-08-10T00:00:00Z"
    )
    let document = MarketingConsentDocument(validAgreement)!
    let setting = MarketingConsentSetting(isAgreed: false, document: document)

    let fetch: MarketingConsentViewModel.Fetch = {
      switch step {
      case "loading":
        return .never()
      case "error":
        return .error(MarketingConsentPreviewError.syntheticFailure)
      case "unavailable":
        return .error(MarketingConsentError.documentUnavailable)
      default:
        return .just(setting)
      }
    }

    let viewModel = MarketingConsentViewModel(
      fetch: fetch,
      save: { _ in .empty() },
      mutationIDProvider: { "preview-mutation-0001" },
      initialDraftMutation: step == "changed" ? true : nil
    )
    return MarketingConsentViewController(viewModel: viewModel)
  }
}

private enum MarketingConsentPreviewError: Error {
  case syntheticFailure
}
