import Domain
import RxCocoa
import UIKit
import WebKit

final class LegalDocumentViewController: SettingBaseViewController {
  private let mainView = LegalDocumentView()
  private let viewModel: LegalDocumentViewModel
  private let previewHTML: String?
  private var sourceURL: URL?
  private var currentDocument: LegalDocument?
  private lazy var webView = makeWebView()

  init(viewModel: LegalDocumentViewModel, previewHTML: String? = nil) {
    self.viewModel = viewModel
    self.previewHTML = previewHTML
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func loadView() {
    view = mainView
  }

  override func makeUI() {
    mainView.webContainer.addSubview(webView)
    webView.snp.makeConstraints { $0.edges.equalToSuperview() }
  }

  override func navigationSetting() {
    super.navigationSetting()
    title = viewModel.kind.displayTitle
  }

  override func bindViewModel() {
    let output = viewModel.transform(input: .init(
      initialTrigger: .just(()),
      retryTrigger: mainView.retryButton.rx.tap.asSignal()
    ))

    output.state
      .drive(with: self) { owner, state in
        if case let .loaded(document) = state {
          owner.load(document)
        } else {
          owner.mainView.render(state)
        }
      }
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

  private func load(_ document: LegalDocument) {
    navigationItem.title = viewModel.kind.displayTitle
    currentDocument = document
    sourceURL = document.detailURL
    mainView.render(.loading)
    if let previewHTML {
      webView.loadHTMLString(previewHTML, baseURL: document.detailURL)
    } else {
      var request = URLRequest(url: document.detailURL)
      request.cachePolicy = .reloadRevalidatingCacheData
      request.timeoutInterval = 20
      webView.load(request)
    }
  }

  private func canNavigate(to candidate: URL?) -> Bool {
    guard let candidate, let sourceURL else { return false }
    if previewHTML != nil, candidate.absoluteString == "about:blank" {
      return true
    }
    return LegalDocumentURLPolicy.isSameHTTPSOrigin(candidate, as: sourceURL)
  }

}

extension LegalDocumentViewController: WKNavigationDelegate {
  func webView(
    _ webView: WKWebView,
    decidePolicyFor navigationAction: WKNavigationAction,
    decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
  ) {
    guard
      navigationAction.targetFrame?.isMainFrame == true,
      canNavigate(to: navigationAction.request.url)
    else {
      decisionHandler(.cancel)
      return
    }
    decisionHandler(.allow)
  }

  func webView(
    _ webView: WKWebView,
    decidePolicyFor navigationResponse: WKNavigationResponse,
    decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void
  ) {
    decisionHandler(canNavigate(to: navigationResponse.response.url) ? .allow : .cancel)
  }

  func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
    mainView.render(.error("문서를 불러오지 못했어요. 연결 상태를 확인해 주세요."))
  }

  func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
    mainView.render(.error("문서를 표시하지 못했어요. 다시 시도해 주세요."))
  }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    guard let currentDocument else { return }
    mainView.render(.loaded(currentDocument))
  }
}

extension LegalDocumentViewController: WKUIDelegate {
  func webView(
    _ webView: WKWebView,
    createWebViewWith configuration: WKWebViewConfiguration,
    for navigationAction: WKNavigationAction,
    windowFeatures: WKWindowFeatures
  ) -> WKWebView? {
    nil
  }
}
