import Domain
import DSKit
import UIKit
import WebKit

final class SignupAgreementDocumentViewController: TFBaseViewController {
  private let documentTitle: String
  private let sourceURL: URL
  private let previewBehavior: PreviewBehavior
  private let closeButton: UIBarButtonItem = .exit
  private lazy var webView = makeWebView()
  private let loadingIndicator = UIActivityIndicatorView(style: .large)

  private let loadingLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.text = "약관 문서를 불러오고 있어요."
    label.textAlignment = .center
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let stateIcon: UIImageView = {
    let view = UIImageView(image: UIImage(systemName: "doc.text.magnifyingglass"))
    view.tintColor = DSKitAsset.Color.primary500.color
    view.contentMode = .scaleAspectFit
    view.isAccessibilityElement = false
    return view
  }()

  private let stateLabel: UILabel = {
    let label = UILabel()
    label.font = .preferredFont(forTextStyle: .body)
    label.adjustsFontForContentSizeCategory = true
    label.numberOfLines = 0
    label.textAlignment = .center
    label.textColor = DSKitAsset.Color.neutral300.color
    return label
  }()

  private let retryButton: UIButton = {
    let button = UIButton(type: .system)
    var configuration = UIButton.Configuration.filled()
    configuration.title = "다시 시도"
    configuration.image = UIImage(systemName: "arrow.clockwise")
    configuration.imagePadding = 8
    configuration.cornerStyle = .fixed
    configuration.background.cornerRadius = 8
    configuration.baseBackgroundColor = DSKitAsset.Color.primary500.color
    configuration.baseForegroundColor = DSKitAsset.Color.neutral700.color
    button.configuration = configuration
    return button
  }()

  private lazy var stateStack = UIStackView(arrangedSubviews: [stateIcon, stateLabel, retryButton])
  private lazy var loadingStack = UIStackView(arrangedSubviews: [loadingIndicator, loadingLabel])

  init(title: String, url: URL) {
    documentTitle = title
    sourceURL = url
    previewBehavior = .production
    super.init(nibName: nil, bundle: nil)
  }

  fileprivate init(title: String, url: URL, previewBehavior: PreviewBehavior) {
    documentTitle = title
    sourceURL = url
    self.previewBehavior = previewBehavior
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func makeUI() {
    view.backgroundColor = DSKitAsset.Color.neutral700.color
    loadingIndicator.color = DSKitAsset.Color.primary500.color
    loadingIndicator.hidesWhenStopped = true
    loadingStack.axis = .vertical
    loadingStack.spacing = 18
    loadingStack.alignment = .center
    loadingStack.isHidden = true
    stateStack.axis = .vertical
    stateStack.spacing = 18
    stateStack.alignment = .fill
    stateStack.isHidden = true

    view.addSubviews(webView, loadingStack, stateStack)
    webView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
    loadingStack.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }
    stateStack.snp.makeConstraints {
      $0.centerY.equalToSuperview()
      $0.leading.trailing.equalToSuperview().inset(40)
    }
    stateIcon.snp.makeConstraints { $0.height.equalTo(36) }
    retryButton.snp.makeConstraints { $0.height.greaterThanOrEqualTo(52) }

    renderInitialState()
  }

  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    navigationController?.setNavigationBarHidden(false, animated: false)
  }

  override func navigationSetting() {
    super.navigationSetting()
    navigationItem.title = documentTitle
    navigationItem.rightBarButtonItem = closeButton
  }

  override func bindViewModel() {
    closeButton.rx.tap
      .subscribe(with: self) { owner, _ in owner.dismiss(animated: true) }
      .disposed(by: disposeBag)

    retryButton.rx.tap
      .subscribe(with: self) { owner, _ in owner.loadDocument() }
      .disposed(by: disposeBag)
  }

  private func makeWebView() -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.websiteDataStore = .nonPersistent()
    configuration.defaultWebpagePreferences.allowsContentJavaScript = false
    configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

    let webView = WKWebView(frame: .zero, configuration: configuration)
    webView.navigationDelegate = self
    webView.uiDelegate = self
    webView.backgroundColor = .clear
    webView.isOpaque = false
    webView.allowsBackForwardNavigationGestures = false
    webView.allowsLinkPreview = false
    return webView
  }

  private func renderInitialState() {
    switch previewBehavior {
    case .production, .html:
      loadDocument()
    case .loading:
      renderLoading()
    case let .failure(message):
      renderFailure(message)
    }
  }

  private func loadDocument() {
    renderLoading()
    switch previewBehavior {
    case let .html(content):
      webView.loadHTMLString(content, baseURL: sourceURL)
    case .loading:
      break
    case .failure:
      renderFailure("약관 문서를 불러오지 못했어요.")
    case .production:
      guard let trustedURL = LegalDocumentURLPolicy.validatedURL(from: sourceURL.absoluteString) else {
        renderFailure("현재 약관 문서를 확인할 수 없어요.")
        return
      }
      var request = URLRequest(url: trustedURL)
      request.cachePolicy = .reloadRevalidatingCacheData
      request.timeoutInterval = 20
      webView.load(request)
    }
  }

  private func renderLoading() {
    webView.isHidden = true
    stateStack.isHidden = true
    loadingStack.isHidden = false
    loadingIndicator.startAnimating()
  }

  private func renderLoaded() {
    webView.isHidden = false
    loadingStack.isHidden = true
    stateStack.isHidden = true
    loadingIndicator.stopAnimating()
  }

  private func renderFailure(_ message: String) {
    webView.isHidden = true
    loadingStack.isHidden = true
    stateLabel.text = message
    stateStack.isHidden = false
    loadingIndicator.stopAnimating()
    UIAccessibility.post(notification: .screenChanged, argument: stateLabel)
  }

  private func canNavigate(to candidate: URL?) -> Bool {
    guard
      let candidate,
      let trustedSource = LegalDocumentURLPolicy.validatedURL(from: sourceURL.absoluteString)
    else { return false }
    if case .html = previewBehavior, candidate.absoluteString == "about:blank" {
      return true
    }
    return LegalDocumentURLPolicy.isSameHTTPSOrigin(candidate, as: trustedSource)
  }
}

extension SignupAgreementDocumentViewController: WKNavigationDelegate {
  func webView(
    _ webView: WKWebView,
    decidePolicyFor navigationAction: WKNavigationAction,
    decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
  ) {
    let isAllowed = navigationAction.targetFrame?.isMainFrame == true
      && canNavigate(to: navigationAction.request.url)
    decisionHandler(isAllowed ? .allow : .cancel)
  }

  func webView(
    _ webView: WKWebView,
    decidePolicyFor navigationResponse: WKNavigationResponse,
    decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
  ) {
    decisionHandler(canNavigate(to: navigationResponse.response.url) ? .allow : .cancel)
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    renderLoaded()
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
    renderFailure("약관 문서를 불러오지 못했어요. 연결 상태를 확인해 주세요.")
  }

  func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
    renderFailure("약관 문서를 표시하지 못했어요. 다시 시도해 주세요.")
  }
}

extension SignupAgreementDocumentViewController: WKUIDelegate {
  func webView(
    _ webView: WKWebView,
    createWebViewWith configuration: WKWebViewConfiguration,
    for navigationAction: WKNavigationAction,
    windowFeatures: WKWindowFeatures
  ) -> WKWebView? {
    nil
  }
}

fileprivate enum PreviewBehavior {
  case production
  case html(String)
  case loading
  case failure(String)
}

public enum SignupAgreementDocumentPreviewFactory {
  public static func make(step: String) -> UIViewController {
    let url = URL(string: "https://legal.example.test/terms/preview-2026-08-10.1")!
    let behavior: PreviewBehavior
    switch step {
    case "loading":
      behavior = .loading
    case "error":
      behavior = .failure("약관 문서를 불러오지 못했어요. 연결 상태를 확인해 주세요.")
    case "unavailable":
      behavior = .failure("현재 약관 문서를 확인할 수 없어요. 잠시 후 다시 시도해 주세요.")
    default:
      behavior = .html(previewHTML)
    }
    return SignupAgreementDocumentViewController(
      title: "서비스 이용약관",
      url: url,
      previewBehavior: behavior
    )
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
  <div class="tag">합성 미리보기</div><h1>서비스 이용약관</h1>
  <div class="meta">preview-2026-08-10.1 · ko-KR</div>
  <h2>1. 적용 범위</h2><p>이 화면은 가입 약관 뷰어의 시각 검증용 합성 문서입니다.</p>
  <h2>2. 필수·선택 동의</h2><p>필수 약관 전체 동의는 선택 마케팅 동의를 변경하지 않습니다.</p>
  <h2>3. 문서 제공</h2><p>승인된 문서와 서버 증거 계약이 연결되기 전에는 프로덕션 약관으로 사용하지 않습니다.</p>
  </body></html>
  """
}
