import Domain
import RxSwift
import UIKit

public enum LegalDocumentPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let agreement = AgreementElement(
      name: LegalDocumentKind.privacyPolicy.agreementName,
      subject: "개인정보 처리방침",
      isRequired: true,
      description: "합성 미리보기 문서",
      detailLink: "https://legal.example.test/privacy/preview-2026-08-10.1",
      documentVersion: "preview-2026-08-10.1",
      locale: "ko-KR",
      effectiveAt: "2026-08-10T00:00:00Z"
    )
    let document = LegalDocument(agreement, kind: .privacyPolicy)!
    let fetch: LegalDocumentViewModel.Fetch = {
      switch step {
      case "loading": return .never()
      case "error": return .error(LegalDocumentPreviewError.syntheticFailure)
      case "unavailable": return .error(LegalDocumentError.documentUnavailable)
      default: return .just(document)
      }
    }
    let viewModel = LegalDocumentViewModel(kind: .privacyPolicy, fetch: fetch)
    return LegalDocumentViewController(viewModel: viewModel, previewHTML: previewHTML)
  }

  private static let previewHTML = """
  <!doctype html>
  <html lang="ko"><head><meta name="viewport" content="width=device-width, initial-scale=1">
  <style>
  * { box-sizing:border-box; }
  body { background:#151515; color:#f5f5f5; font:-apple-system-body; margin:0; padding:28px 24px 80px; line-height:1.65; overflow-wrap:anywhere; }
  .tag { color:#ffd43b; font:-apple-system-caption1; font-weight:700; }
  h1 { font:-apple-system-title1; font-weight:700; line-height:1.3; margin:10px 0 8px; }
  .meta { color:#a5a5a5; font:-apple-system-footnote; margin-bottom:28px; }
  h2 { font:-apple-system-headline; margin-top:28px; } p { color:#d5d5d5; }
  </style></head><body>
  <div class="tag">합성 미리보기</div><h1>개인정보 처리방침</h1>
  <div class="meta">preview-2026-08-10.1 · ko-KR</div>
  <h2>1. 수집하는 정보</h2><p>이 화면은 시각 검증용 합성 문서입니다. 실제 개인정보를 포함하지 않습니다.</p>
  <h2>2. 이용 목적</h2><p>서비스 제공에 필요한 목적과 선택 목적을 구분해 안내합니다.</p>
  <h2>3. 보관 및 삭제</h2><p>승인된 정책과 서버 증거 계약이 연결되기 전에는 프로덕션 문서로 사용하지 않습니다.</p>
  </body></html>
  """
}

private enum LegalDocumentPreviewError: Error {
  case syntheticFailure
}
