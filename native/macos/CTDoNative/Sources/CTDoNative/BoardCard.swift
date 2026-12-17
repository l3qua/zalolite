import SwiftUI
import WebKit
import NativeBridge

/// Official-account card (Zalo notices, `chat.list.action` and `chat.ecard`), read from the
/// `board` card the core sends: header parts with a large picture, then child rows.
struct BoardCardInfo: Equatable {
    struct Part: Equatable {
        let title: String
        let detail: String?
        let thumbnail: URL?
        let url: URL?
        let header: Bool
    }
    let parts: [Part]
    /// The full page of a Zalo broadcast (`chat.webcontent`); the card shows its summary.
    let page: URL?

    init?(_ message: MessageSnapshot) {
        guard message.card?["kind"]?.string == "board", case .array(let items)? = message.card?["parts"] else { return nil }
        let parts = items.compactMap { item -> Part? in
            guard let title = item["title"]?.string, !title.isEmpty else { return nil }
            let detail = item["desc"]?.string?.trimmingCharacters(in: .whitespacesAndNewlines)
            return Part(title: title, detail: detail?.isEmpty == false ? detail : nil,
                        thumbnail: safeWebURL(item["thumb"]?.string), url: safeWebURL(item["url"]?.string),
                        header: item["header"]?.bool ?? false)
        }
        guard !parts.isEmpty else { return nil }
        self.parts = parts
        page = safeWebURL(message.card?["page"]?.string)
    }
}

struct BoardCard: View {
    let info: BoardCardInfo
    let time: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(info.parts.enumerated()), id: \.offset) { index, part in
                if index > 0 { Divider() }
                if part.header { header(part, last: index == info.parts.count - 1) } else { child(part) }
            }
            if !(info.parts.last?.header ?? false) {
                Text(time, format: .dateTime.hour().minute()).font(.system(size: 10)).monospacedDigit().foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal, 12).padding(.bottom, 8)
            }
        }
        .frame(width: 300, alignment: .leading)
        .background(Color(nsColor: .textBackgroundColor).opacity(0.96))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Color.primary.opacity(0.08), lineWidth: 1) }
        .shadow(color: .black.opacity(0.07), radius: 2, y: 1)
    }

    private func header(_ part: BoardCardInfo.Part, last: Bool) -> some View {
        Button { open(part) } label: {
            VStack(alignment: .leading, spacing: 0) {
                if let thumbnail = part.thumbnail {
                    picture(thumbnail).frame(width: 300, height: 168).clipped()
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(verbatim: part.title).font(.system(size: 14, weight: .semibold)).foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let detail = part.detail {
                        Text(verbatim: detail).font(.system(size: 12.5)).foregroundStyle(.secondary)
                            .lineLimit(info.page == nil ? nil : 12)
                            .fixedSize(horizontal: false, vertical: true).textSelection(.enabled)
                    }
                    if info.page != nil, part.header {
                        Text("Xem đầy đủ").font(.system(size: 12.5, weight: .medium)).foregroundStyle(Color.accentColor)
                    }
                    if last {
                        Text(time, format: .dateTime.hour().minute()).font(.system(size: 10)).monospacedDigit().foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
                .padding(.horizontal, 12).padding(.vertical, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(part.url == nil && info.page == nil)
        .help(part.url?.absoluteString ?? (info.page == nil ? "" : "Xem đầy đủ"))
        .contextMenu { menu(part) }
    }

    private func child(_ part: BoardCardInfo.Part) -> some View {
        Button { open(part) } label: {
            HStack(spacing: 10) {
                Text(verbatim: part.title).font(.system(size: 13)).foregroundStyle(.primary).lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let thumbnail = part.thumbnail {
                    picture(thumbnail).frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(part.url == nil)
        .help(part.url?.absoluteString ?? "")
        .contextMenu { menu(part) }
    }

    private func picture(_ url: URL) -> some View {
        ZStack {
            Color.primary.opacity(0.06)
            AsyncImage(url: url) { phase in
                if let image = phase.image { image.resizable().scaledToFill() }
                else if phase.error != nil { Image(systemName: "photo").font(.system(size: 22)).foregroundStyle(.tertiary) }
                else { ProgressView().controlSize(.small) }
            }
        }
    }

    @ViewBuilder private func menu(_ part: BoardCardInfo.Part) -> some View {
        if let url = part.url {
            Button("Mở liên kết") { NSWorkspace.shared.open(url) }
            Button("Sao chép liên kết") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(url.absoluteString, forType: .string) }
        }
        Button("Sao chép nội dung") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString([part.title, part.detail].compactMap { $0 }.joined(separator: "\n"), forType: .string)
        }
    }

    private func open(_ part: BoardCardInfo.Part) {
        if let url = part.url { NSWorkspace.shared.open(url) }
        else if part.header, let page = info.page { BroadcastPageWindow.show(page, title: part.title) }
    }
}

/// A Zalo broadcast page in its own window, as Zalo PC draws it. The page is Zalo's static HTML; it
/// runs no scripts here, and links it holds open in the browser.
@MainActor final class BroadcastPageWindow: NSObject, WKNavigationDelegate {
    private static var open: [URL: BroadcastPageWindow] = [:]
    private let window: NSWindow
    private let web: WKWebView
    private let page: URL

    static func show(_ page: URL, title: String) {
        if let existing = open[page] { existing.window.makeKeyAndOrderFront(nil); return }
        let controller = BroadcastPageWindow(page: page, title: title)
        open[page] = controller
        controller.window.center()
        controller.window.makeKeyAndOrderFront(nil)
        controller.load()
    }

    private init(page: URL, title: String) {
        self.page = page
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        configuration.websiteDataStore = .nonPersistent()
        web = WKWebView(frame: NSRect(x: 0, y: 0, width: 400, height: 640), configuration: configuration)
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 640),
                          styleMask: [.titled, .closable, .resizable, .miniaturizable], backing: .buffered, defer: false)
        super.init()
        window.title = title
        window.isReleasedWhenClosed = false
        window.contentView = web
        web.navigationDelegate = self
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: window, queue: .main) { _ in
            MainActor.assumeIsolated { BroadcastPageWindow.open[page] = nil }
        }
    }

    /// Zalo serves the page as a download, so it is read here and handed to the view as HTML.
    private func load() {
        let page = self.page
        Task { [weak self] in
            let html: String?
            do {
                let (data, response) = try await URLSession.shared.data(from: page)
                let ok = (response as? HTTPURLResponse).map { (200..<300).contains($0.statusCode) } ?? false
                html = ok && data.count <= 2_000_000 ? String(decoding: data, as: UTF8.self) : nil
            } catch { html = nil }
            guard let self else { return }
            if let html { self.web.loadHTMLString(html, baseURL: page) }
            else { self.web.loadHTMLString("<p style='font:13px -apple-system;color:gray;padding:24px'>Không tải được nội dung. Hãy thử lại sau.</p>", baseURL: nil) }
        }
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void) {
        // The page itself loads in place; anything the reader clicks opens in the browser.
        if action.navigationType == .other { decisionHandler(.allow); return }
        if let url = action.request.url, url.scheme == "https" || url.scheme == "http" { NSWorkspace.shared.open(url) }
        decisionHandler(.cancel)
    }
}
