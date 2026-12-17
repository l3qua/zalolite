import AppKit
import SwiftUI
import NativeBridge

struct FeatureSectionSidebar: View {
 @EnvironmentObject var store: AppStore
 var body: some View {
  VStack(alignment: .leading, spacing: 8) {
   Button { store.workspaceSection = .messages } label: { Label("Tin nhắn", systemImage: "chevron.left").font(.callout.weight(.medium)) }
    .buttonStyle(.plain).foregroundStyle(.tint).help("Quay lại danh sách tin nhắn")
   Text(store.workspaceSection == .contacts ? "Danh bạ" : "Đã lưu").font(.title3.bold())
   if store.workspaceSection == .contacts {
    VStack(alignment: .leading, spacing: 2) {
     ForEach(ContactSection.allCases) { section in
      let selected = section == store.contactSection
      Button { store.contactSection = section } label: {
       HStack(spacing: 10) {
        Image(systemName: section.symbol).font(.system(size: 14, weight: .medium)).frame(width: 22)
         .foregroundStyle(selected ? Color.accentColor : .secondary)
        Text(section.rawValue).fontWeight(selected ? .semibold : .regular)
        Spacer(minLength: 4)
        if section == .invitations, !store.features.friendInvitations.isEmpty {
         Text("\(store.features.friendInvitations.count)").font(.caption.weight(.bold)).monospacedDigit()
          .foregroundStyle(.white).padding(.horizontal, 7).padding(.vertical, 2).background(Color.red, in: Capsule())
        }
       }
       .padding(.horizontal, 12).padding(.vertical, 7)
       .foregroundStyle(Color(nsColor: .labelColor))
       .background { if selected { Capsule().fill(Color.accentColor.opacity(0.16)) } }
       .contentShape(Capsule())
      }.buttonStyle(.plain)
     }
    }.padding(.horizontal, -6)
    Button { store.showingContactLookup = true } label: { Label("Tìm bạn mới…", systemImage: "magnifyingglass").padding(.horizontal, 4) }
     .glassButton().controlSize(.large).disabled(!store.supports("lookup_phone")).padding(.top, 2)
   } else {
    Label("Đánh dấu và ghim trên máy", systemImage: "bookmark")
    Label("Nhắc hẹn riêng", systemImage: "bell.badge")
    Button("Tin nhắn nhanh…") { store.showingQuickReplies = true }
   }
   Spacer()
   Text(verbatim: store.session.name).font(.headline)
   Text(verbatim: store.connection).font(.caption).foregroundStyle(.secondary)
  }.padding(.horizontal, 18).padding(.vertical, 12).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
 }
}

struct ContactsWorkspace: View {
 @EnvironmentObject var store: AppStore
 @State var query = ""
 @State var ascending = true
 var section: ContactSection { store.contactSection }
 /// Only people and groups are sorted by name; requests stay newest first, as Zalo lists them.
 var sortable: Bool { section == .friends || section == .groups }
 var rows: [FeatureRow] {
  let source: [FeatureRow]
  switch section {
  case .friends: source = store.features.contacts
  case .groups: source = store.features.groups
  case .invitations: source = store.features.friendInvitations
  case .groupInvitations: source = store.features.groupInvitations
  case .blocked: source = store.features.blockedContacts
  }
  let found = source.filter { query.isEmpty || $0.string("name").localizedStandardContains(query) }
  if section == .invitations { return found.sorted { $0.number("time") > $1.number("time") } }
  guard sortable else { return found }
  return found.sorted { ($0.string("name").localizedStandardCompare($1.string("name")) == .orderedAscending) == ascending }
 }
 /// Friends are grouped by first letter; other lists stay flat.
 var sections: [(String, [FeatureRow])] {
  guard section == .friends, query.isEmpty else { return [("", rows)] }
  var order: [String] = []; var groups: [String: [FeatureRow]] = [:]
  for row in rows { let letter = ComposerAssistText.sectionLetter(row.string("name")); if groups[letter] == nil { order.append(letter) }; groups[letter, default: []].append(row) }
  return order.map { ($0, groups[$0] ?? []) }
 }
 /// The list command behind the sections that can arrive incomplete.
 var sectionCommand: String? {
  switch section {
  case .invitations: return "list_friend_requests"
  case .groupInvitations: return "list_group_invitations"
  case .blocked: return "list_blocked_contacts"
  default: return nil
  }
 }
 var searchPrompt: String {
  switch section {
  case .friends: return "Tìm bạn bè"
  case .groups: return "Tìm nhóm"
  case .invitations: return "Tìm người gửi lời mời"
  case .groupInvitations: return "Tìm nhóm mời bạn"
  case .blocked: return "Tìm người đã chặn"
  }
 }
 var countText: String {
  let n = rows.count
  switch section {
  case .friends: return "\(n) bạn"
  case .groups: return "\(n) nhóm"
  case .invitations, .groupInvitations: return "\(n) lời mời"
  case .blocked: return "\(n) người"
  }
 }
 var emptyText: (String, String, String) {
  switch section {
  case .friends: return ("Chưa có bạn bè", "person.2", "Bấm Tìm bạn mới để kết bạn qua số điện thoại.")
  case .groups: return ("Chưa có nhóm", "person.3", "Bấm Tạo nhóm để bắt đầu một nhóm mới.")
  case .invitations: return ("Không có lời mời kết bạn", "person.crop.circle.badge.plus", "Lời mời mới sẽ hiện ở đây.")
  case .groupInvitations: return ("Không có lời mời vào nhóm", "envelope.open", "Khi ai đó mời bạn vào nhóm, lời mời sẽ hiện ở đây.")
  case .blocked: return ("Bạn chưa chặn ai", "hand.raised", "Người bạn chặn sẽ hiện ở đây để bỏ chặn khi cần.")
  }
 }
 var listBusy: Bool { !store.busy.isDisjoint(with: ["list_contacts", "list_groups", "list_friend_requests", "list_group_invitations", "list_blocked_contacts"]) }
 @State private var hoveredRow: String?
 var body: some View {
  VStack(alignment: .leading, spacing: 12) {
   controls
   if let command = sectionCommand, store.features.partialLists.contains(command) {
    Label("Mới tải trang đầu, danh sách có thể chưa đủ.", systemImage: "info.circle").font(.caption).foregroundStyle(.secondary)
   }
   ScrollView {
    LazyVStack(alignment: .leading, spacing: 0, pinnedViews: [.sectionHeaders]) {
     ForEach(sections, id: \.0) { letter, items in
      Section {
       if section == .invitations {
        ForEach(items) { row in FriendRequestCard(row: row).padding(16).platter(RoundedRectangle(cornerRadius: 22, style: .continuous)).padding(.bottom, 10).contextMenu { contactMenu(row) } }
       } else {
        ForEach(Array(items.enumerated()), id: \.element.id) { index, row in contactRow(row, first: index == 0, last: index == items.count - 1) }
       }
      } header: {
       if !letter.isEmpty {
        Text(letter).font(.subheadline.weight(.bold)).foregroundStyle(.secondary)
         .padding(.horizontal, 12).padding(.vertical, 4).nativeGlass(12)
         .padding(.top, 14).padding(.bottom, 8).padding(.leading, 6)
       }
      }
     }
    }.padding(.bottom, 24)
   }
   .scrollIndicators(.automatic)
   .overlay {
    if rows.isEmpty {
     Group {
      if listBusy { ProgressView("Đang tải danh sách…") }
      else if !query.isEmpty { EmptyState("Không có kết quả", systemImage: "magnifyingglass", description: Text("Thử tìm bằng tên khác.")) }
      else { EmptyState(emptyText.0, systemImage: emptyText.1, description: Text(emptyText.2)) }
     }.padding(28).platter(RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
   }
  }.padding(.horizontal, 24).padding(.top, 14).frame(maxWidth: .infinity, maxHeight: .infinity)
   // The pane has no toolbar of its own, so the search row sits at the top edge like the conversation header.
   .ignoresSafeArea(.container, edges: .top)
   .onValueChange(of: store.contactSection) { _, _ in query = ""; reload() }.onAppear { reload() }
 }
 /// One row: search, count and actions. The section name is already on the left, so no title here.
 var controls: some View {
  HStack(spacing: 10) {
   HStack(spacing: 8) {
    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
    TextField(searchPrompt, text: $query).textFieldStyle(.plain)
    if !query.isEmpty {
     Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.tertiary) }.buttonStyle(.plain).accessibilityLabel("Xóa tìm kiếm")
    }
   }.padding(.horizontal, 14).padding(.vertical, 8).nativeGlass(18).frame(maxWidth: 420)
   Text(countText).font(.callout).foregroundStyle(.secondary).monospacedDigit().lineLimit(1).fixedSize()
   Spacer(minLength: 4)
   HStack(spacing: 8) {
    if sortable {
     Button { ascending.toggle() } label: { Label(ascending ? "A–Z" : "Z–A", systemImage: "arrow.up.arrow.down") }
      .glassButton().fixedSize().help("Đổi thứ tự sắp xếp")
    }
    if sortable, store.supports("create_group") {
     Button { store.showingCreateGroup = true } label: { Label("Tạo nhóm", systemImage: "person.3") }.glassButton().fixedSize()
    }
    Button { reload(force: true) } label: { Image(systemName: "arrow.clockwise").frame(width: 16) }.glassButton()
     .help("Tải lại danh sách từ Zalo").accessibilityLabel("Làm mới").disabled(listBusy)
   }.controlSize(.large).glassGroup()
  }
 }
 @ViewBuilder func contactRow(_ row: FeatureRow, first: Bool, last: Bool) -> some View {
  HStack(spacing: 12) {
   AvatarView(name: row.string("name"), url: row.string("avatar"), size: 40, group: section == .groups || section == .groupInvitations)
   VStack(alignment: .leading, spacing: 2) {
    Text(verbatim: row.string("name")).font(.body.weight(.medium)).lineLimit(1).truncationMode(.tail)
    if row.number("member_count") > 0 { Text("\(Int(row.number("member_count"))) thành viên").font(.caption).foregroundStyle(.secondary) }
   }.frame(maxWidth: .infinity, alignment: .leading).layoutPriority(1)
   switch section {
   case .groupInvitations:
    Button("Tham gia") { store.send("join_group_invitation", parameters: ["thread_id": .string(row.id)]) }.glassButton(prominent: true).fixedSize()
   case .blocked:
    Button("Bỏ chặn") { store.send("set_contact_blocked", parameters: ["user_id": .string(row.id), "blocked": .bool(false)]) }.glassButton().fixedSize()
   default:
    Button { store.openContact(row) } label: { Image(systemName: "bubble.left.fill").frame(width: 18) }
     .glassButton().help("Nhắn tin").accessibilityLabel("Nhắn tin")
     .opacity(hoveredRow == row.id ? 1 : 0.75)
     .disabled(!store.supports("open_contact") && !store.threads.contains { $0.id == row.id })
   }
  }
  .padding(.horizontal, 14).padding(.vertical, 9)
  .overlay(alignment: .bottom) { if !last { Rectangle().fill(Color.primary.opacity(0.08)).frame(height: 0.5).padding(.leading, 66) } }
  .platter(PlatterSlice(top: first, bottom: last, radius: 22), hovered: hoveredRow == row.id)
  .contentShape(Rectangle())
  .onHover { inside in if inside { hoveredRow = row.id } else if hoveredRow == row.id { hoveredRow = nil } }
  .onTapGesture(count: 2) { if section == .friends || section == .groups { store.openContact(row) } }
  .contextMenu { contactMenu(row) }
 }
 @ViewBuilder func contactMenu(_ row: FeatureRow) -> some View {
  Button("Nhắn tin", systemImage: "bubble.left") { store.openContact(row) }
  Button("Sao chép tên", systemImage: "doc.on.doc") { NSPasteboard.general.clearContents(); NSPasteboard.general.setString(row.string("name"), forType: .string) }
  if store.contactSection == .friends {
   if let thread = store.threads.first(where: { $0.id == row.id && !$0.isGroup }), store.supports("update_alias") { Button("Đặt tên gợi nhớ…", systemImage: "pencil") { store.aliasThread = thread } }
   if store.supports("create_group") { Button("Tạo nhóm với người này…", systemImage: "person.3") { store.groupSeed = row } }
   if store.supports("add_group_members") { Button("Thêm vào nhóm…", systemImage: "person.crop.circle.badge.plus") { store.addToGroupUser = row } }
   if store.supports("set_contact_blocked") { Divider(); Button("Chặn…", systemImage: "hand.raised", role: .destructive) { store.blockCandidate = row } }
  }
  if store.contactSection == .groups, let thread = store.threads.first(where: { $0.id == row.id && $0.isGroup }), store.supports("add_group_members") {
   Button("Thêm thành viên…", systemImage: "person.badge.plus") { store.groupToInvite = thread }
  }
 }
 func reload(force: Bool = false){store.workspaceSection = .contacts;store.loadContactLists(force: force);let command = store.contactSection == .invitations ? "list_friend_requests" : store.contactSection == .groupInvitations ? "list_group_invitations" : store.contactSection == .blocked ? "list_blocked_contacts" : "";if !command.isEmpty && store.supports(command) && !store.busy.contains(command){store.send(command)}}
}

struct SavedWorkspace: View {
 @EnvironmentObject var store: AppStore
 @State var tab = "bookmarks"
 @State var query = ""
 var body: some View {
  VStack(alignment: .leading, spacing: 18) {
   Text("Nội dung đã lưu").font(.title.bold())
   Text("Lưu riêng trên máy cho tài khoản này.").foregroundStyle(.secondary)
   Picker("Nội dung", selection: $tab) { Text("Đánh dấu").tag("bookmarks"); Text("Ghim trên máy").tag("pinned_messages"); Text("Nhắc hẹn").tag("reminders"); Text("Hội thoại ẩn").tag("hidden") }.pickerStyle(.segmented).labelsHidden()
   TextField(tab == "hidden" ? "Tìm hội thoại ẩn" : "Tìm nội dung đã lưu", text: $query).textFieldStyle(.roundedBorder)
   if tab == "hidden" { hiddenList } else {
   List(store.features.rows(tab).filter { query.isEmpty || $0.string("text", "title").localizedStandardContains(query) }) { row in
    HStack(alignment: .top) {
     VStack(alignment: .leading, spacing: 6) {
      Text(verbatim: row.string("text", "title")).textSelection(.enabled)
      if tab == "reminders" { Text(bridgeDate(row.number("remind_at")), format: .dateTime.day().month().hour().minute()).font(.caption).foregroundStyle(.secondary) }
      else { Text(verbatim: row.string("sender")).font(.caption).foregroundStyle(.secondary) }
     }
     Spacer()
     if let thread = store.threads.first(where: { $0.id == row.string("thread_id") }) {
      if tab != "reminders" && !row.string("message_id").isEmpty { Button("Đến tin gốc") { store.jump(toThread: thread.id, messageID: row.string("message_id")) } }
      else { Button("Mở hội thoại") { store.selectThread(thread.id) } }
      if tab == "bookmarks" { Button { store.featureThread("bookmark_message", thread: thread, values: ["message_id": .string(row.string("message_id")), "bookmarked": .bool(false)]) } label: { Image(systemName: "star.slash") }.help("Bỏ đánh dấu") }
      if tab == "pinned_messages" { Button { store.featureThread("pin_message_local", thread: thread, values: ["message_id": .string(row.string("message_id")), "pinned": .bool(false)]) } label: { Image(systemName: "pin.slash") }.help("Bỏ ghim trên máy") }
     }
     if tab == "reminders" { Button(role: .destructive) { store.send("delete_reminder", parameters: ["id": .string(row.id)]) } label: { Image(systemName: "trash") } }
    }.padding(.vertical, 8)
   }.listStyle(.inset).scrollContentBackground(.hidden)
    .overlay { if store.features.rows(tab).isEmpty { EmptyState("Chưa có nội dung", systemImage: "bookmark", description: Text("Dùng menu của tin nhắn hoặc hội thoại để lưu vào đây.")) } }
   }
  }.padding(26).background { WorkspaceBackdrop() }.onAppear { store.reloadWorkspaceFeatures() }
 }
 /// Hidden conversations stay behind macOS authentication for the current session.
 @ViewBuilder var hiddenList: some View {
  if !store.hiddenUnlocked {
   VStack(spacing: 14) {
    Image(systemName: "eye.slash").font(.system(size: 38)).foregroundStyle(.tint)
    Text("Xác thực bằng tài khoản macOS để xem hội thoại đã ẩn.").foregroundStyle(.secondary)
    Button("Xác thực") { NativeSystem.unlock { store.hiddenUnlocked = $0 } }.buttonStyle(.borderedProminent)
    Text("Đây là lớp bảo vệ trên máy này, không phải mã PIN ẩn trò chuyện của Zalo.").font(.caption).foregroundStyle(.secondary)
   }.frame(maxWidth: .infinity, maxHeight: .infinity)
  } else {
   List(store.hiddenThreads.filter { query.isEmpty || $0.name.localizedStandardContains(query) }) { thread in
    HStack(spacing: 12) {
     ThreadAvatar(thread: thread, size: 36)
     Text(verbatim: thread.name).font(.headline)
     Spacer()
     Button("Hiện lại") { store.featureThread("hide_thread", thread: thread, values: ["hide": .bool(false)]) }.disabled(store.busy.contains("hide_thread"))
    }.padding(.vertical, 6)
   }.listStyle(.inset).scrollContentBackground(.hidden)
    .overlay { if store.hiddenThreads.isEmpty { EmptyState("Không có hội thoại ẩn", systemImage: "eye", description: Text("Hội thoại bạn ẩn từ menu sẽ nằm ở đây.")) } }
  }
 }
}

struct ThreadManagementMenu: View {
 @EnvironmentObject var store: AppStore
 let thread: ThreadSnapshot
 @ObservedObject private var bridge = AIBridgeSettings.shared
 var body: some View {
  if bridge.enabled && !store.demo { Button(bridge.isShared(thread) ? "Ngừng chia sẻ với trợ lý AI" : "Chia sẻ với trợ lý AI", systemImage: "sparkles") { bridge.toggle(thread) } }
  if store.supports("set_thread_priority") { let priority = store.isPriority(thread); Button(priority ? "Chuyển sang mục Khác" : "Đưa vào Ưu tiên", systemImage: priority ? "tray" : "star") { store.featureThread("set_thread_priority", thread: thread, values: ["priority": .bool(!priority)]) } }
  if !thread.isGroup && store.supports("update_alias") { Button("Đặt tên gợi nhớ…", systemImage: "pencil") { store.aliasThread = thread } }
  if store.supports("set_thread_category") { Button("Phân loại…", systemImage: "tag") { store.threadOptions = thread } }
  if store.supports("mark_thread_unread") { Button(thread.hasUnread ? "Đánh dấu đã đọc" : "Đánh dấu chưa đọc", systemImage: "circle.badge") { store.featureThread("mark_thread_unread", thread: thread, values: ["unread": .bool(!thread.hasUnread)]) } }
  if !thread.isGroup {
   if store.supports("add_group_members") { Button("Thêm vào nhóm…", systemImage: "person.crop.circle.badge.plus") { store.addToGroupUser = store.contactRow(for: thread) } }
   if store.supports("create_group") { Button("Tạo nhóm với người này…", systemImage: "person.3") { store.groupSeed = store.contactRow(for: thread) } }
  } else if store.supports("add_group_members") { Button("Thêm thành viên…", systemImage: "person.badge.plus") { store.groupToInvite = thread } }
  if store.supports("upsert_reminder") { Button("Tạo nhắc hẹn…", systemImage: "bell.badge") { store.reminderThread = thread } }
  if store.supports("hide_thread") { Button("Ẩn hội thoại", systemImage: "eye.slash") { store.featureThread("hide_thread", thread: thread, values: ["hide": .bool(true)]) } }
  if store.supports("delete_thread") { Divider(); Button("Xóa hội thoại…", systemImage: "trash", role: .destructive) { store.destructiveThread = thread } }
 }
}

/// Local category for a conversation (kept on this Mac only).
struct ThreadOptionsView: View {
 @EnvironmentObject var store: AppStore
 @Environment(\.dismiss) var dismiss
 let thread: ThreadSnapshot
 @State var category = ""
 var body: some View {
  VStack(alignment: .leading, spacing: 16) {
   Text("Phân loại hội thoại").font(.title3.bold())
   Text("Nhóm \(thread.name) vào một mục để lọc nhanh. Phân loại chỉ lưu trên máy này.").font(.callout).foregroundStyle(.secondary)
   TextField("Ví dụ: Công việc, Gia đình", text: $category).textFieldStyle(.roundedBorder)
   HStack { Spacer(); Button("Hủy") { dismiss() }.keyboardShortcut(.cancelAction)
    Button("Lưu") { store.featureThread("set_thread_category", thread: thread, values: ["category": .string(category)]); dismiss() }
     .buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction) }
  }.padding(22).frame(width: 400).onAppear { category = store.features.thread(thread.id)?.string("category") ?? "" }
 }
}

/// Zalo's "Đặt tên gợi nhớ": one nickname, saved on Zalo and shown only to this account.
struct AliasEditor: View {
 @EnvironmentObject var store: AppStore
 @Environment(\.dismiss) var dismiss
 let thread: ThreadSnapshot
 @State var alias = ""
 private var zaloName: String { store.originalNames[thread.id] ?? thread.name }
 var body: some View {
  VStack(spacing: 14) {
   Text("Đặt tên gợi nhớ").font(.headline).frame(maxWidth: .infinity, alignment: .leading)
   AvatarView(name: zaloName, url: thread.avatar, size: 72)
   (Text("Hãy đặt cho ") + Text(verbatim: zaloName).bold() + Text(" một cái tên dễ nhớ.\nLưu ý: Tên gợi nhớ sẽ chỉ hiển thị riêng với bạn."))
    .font(.callout).multilineTextAlignment(.center).foregroundStyle(.secondary)
   TextField("Tên gợi nhớ", text: $alias).textFieldStyle(.roundedBorder).font(.system(size: 14))
   HStack { Spacer(); Button("Hủy") { dismiss() }.keyboardShortcut(.cancelAction)
    Button("Xác nhận") {
     let value = alias.trimmingCharacters(in: .whitespacesAndNewlines)
     // An empty name, or the person's own Zalo name, removes the nickname.
     store.featureThread("update_alias", thread: thread, values: ["alias": .string(value == zaloName ? "" : value)])
     dismiss()
    }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction) }
  }
  .padding(22).frame(width: 380)
  .onAppear { alias = store.aliases[thread.id] ?? store.features.thread(thread.id)?.string("alias") ?? thread.name }
 }
}

struct ReminderEditor: View {
 @EnvironmentObject var store: AppStore
 @Environment(\.dismiss) var dismiss
 let thread: ThreadSnapshot
 @State var title = ""
 @State var date = Date().addingTimeInterval(3600)
 var body: some View {
  VStack(alignment: .leading, spacing: 20) {
   Text("Nhắc hẹn riêng").font(.title2.bold()); Text("Nhắc hẹn không tự gửi tin nhắn.").foregroundStyle(.secondary)
   TextField("Việc cần nhớ", text: $title).textFieldStyle(.roundedBorder); DatePicker("Nhắc tôi lúc", selection: $date, in: Date()...)
   HStack { Button("Hủy") { dismiss() }; Spacer(); Button("Tạo nhắc hẹn") { store.send("upsert_reminder", parameters: ["id": .string(UUID().uuidString), "thread_id": .string(thread.id), "title": .string(title), "remind_at": .number(date.timeIntervalSince1970.rounded(.down)), "completed": .bool(false)]); dismiss() }.buttonStyle(.borderedProminent).disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
  }.padding(26).frame(width: 450)
 }
}

struct QuickRepliesView: View {
 @EnvironmentObject var store: AppStore
 @Environment(\.dismiss) var dismiss
 @State var shortcut = ""
 @State var text = ""
 var body: some View {
  VStack(alignment: .leading, spacing: 16) {
   HStack { Text("Tin nhắn nhanh").font(.title2.bold()); Spacer(); Button("Đóng") { dismiss() } }
   Text("Chèn vào bản nháp; chỉ gửi khi bạn nhấn Gửi.").foregroundStyle(.secondary)
   List(store.features.rows("quick_replies")) { row in HStack { VStack(alignment: .leading) { Text("/" + row.string("shortcut")).bold(); Text(verbatim: row.string("text")).lineLimit(3) }; Spacer(); Button("Chèn") { store.draft += (store.draft.isEmpty ? "" : "\n") + row.string("text"); dismiss() }.disabled(store.selectedThread == nil); Button(role: .destructive) { store.send("delete_quick_reply", parameters: ["id": .string(row.id)]) } label: { Image(systemName: "trash") } } }
   Divider(); TextField("Phím gợi nhớ", text: $shortcut).textFieldStyle(.roundedBorder); TextField("Nội dung mẫu", text: $text, axis: .vertical).textFieldStyle(.roundedBorder).lineLimit(2...5)
   Button("Lưu mẫu mới") { store.send("upsert_quick_reply", parameters: ["id": .string(UUID().uuidString), "shortcut": .string(shortcut), "text": .string(text)]); shortcut = ""; text = "" }.disabled(shortcut.isEmpty || text.isEmpty || !store.supports("upsert_quick_reply"))
  }.padding(26).frame(width: 550, height: 510).onAppear { store.reloadWorkspaceFeatures() }
 }
}

struct MessageDetailsView: View {
 @Environment(\.dismiss) var dismiss
 let message: MessageSnapshot
 var body: some View {
  VStack(alignment: .leading, spacing: 18) {
   HStack { Text("Chi tiết tin nhắn").font(.title2.bold()); Spacer(); Button("Đóng") { dismiss() } }
   Form { LabeledContent("Mã tin", value: message.id); LabeledContent("Người gửi", value: message.senderName); LabeledContent("Thời gian", value: message.date.formatted(date: .abbreviated, time: .standard)); LabeledContent("Loại", value: message.messageType) }.textSelection(.enabled)
   ScrollView { Text(verbatim: message.text).frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled) }
  }.padding(26).frame(width: 530, height: 390)
 }
}

/// The note and date a sender attached to a friend request, as Zalo shows them.
/// A received friend request. The note is drawn as a chat bubble, since it is the first message
/// this person sent; the answers sit under it so the name always keeps its full width.
struct FriendRequestCard: View {
 @EnvironmentObject var store: AppStore
 let row: FeatureRow
 var body: some View {
  let note = row.string("message").trimmingCharacters(in: .whitespacesAndNewlines)
  let time = row.number("time")
  HStack(alignment: .top, spacing: 12) {
   AvatarView(name: row.string("name"), url: row.string("avatar"), size: 44)
   VStack(alignment: .leading, spacing: 8) {
    HStack(alignment: .firstTextBaseline) {
     Text(verbatim: row.string("name")).font(.body.weight(.semibold)).lineLimit(1)
     Spacer(minLength: 8)
     if time > 0 {
      Text(Date(timeIntervalSince1970: time / 1000), format: .relative(presentation: .named))
       .font(.caption).foregroundStyle(.secondary).lineLimit(1).fixedSize()
     }
    }
    if !note.isEmpty {
     Text(verbatim: note).font(.callout).lineLimit(4).textSelection(.enabled)
      .padding(.horizontal, 12).padding(.vertical, 8)
      .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    HStack(spacing: 8) {
     Button("Đồng ý") { store.send("accept_friend", parameters: ["user_id": .string(row.id)]) }
      .glassButton(prominent: true).disabled(store.busy.contains("accept_friend"))
     Button("Từ chối") { store.send("reject_friend", parameters: ["user_id": .string(row.id)]) }
      .glassButton().disabled(store.busy.contains("reject_friend"))
     Button("Nhắn tin") { store.openContact(row) }.glassButton()
      .disabled(!store.supports("open_contact") && !store.threads.contains { $0.id == row.id })
    }.controlSize(.regular).fixedSize()
   }.frame(maxWidth: .infinity, alignment: .leading)
  }
 }
}

/// A row above the conversation list while friend requests wait for an answer.
struct FriendRequestsBanner: View {
 @EnvironmentObject var store: AppStore
 var body: some View {
  let count = store.features.friendInvitations.count
  if count > 0 && store.supports("list_friend_requests") {
   Button { store.showFriendRequests() } label: {
    HStack(spacing: 8) {
     Image(systemName: "person.crop.circle.badge.plus").foregroundStyle(.tint)
     Text("\(count) lời mời kết bạn").font(.callout.weight(.medium))
     Spacer(minLength: 0)
     Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
    }.padding(.horizontal, 16).padding(.vertical, 6).contentShape(Rectangle())
   }.buttonStyle(.plain).padding(.bottom, 4).help("Mở danh sách lời mời kết bạn")
  }
 }
}
