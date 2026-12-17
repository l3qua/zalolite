# Changelog

Mọi thay đổi đáng chú ý của Zalolite (`ctdozlite`) được ghi nhận tại tệp này. Trang Releases trên GitHub chỉ giữ bản mới nhất; lịch sử các bản trước nằm ở đây theo chuẩn [Keep a Changelog](https://keepachangelog.com/vi/1.1.0/) và [Semantic Versioning](https://semver.org/).
Xem thêm quy ước tại [ADR 0003 — Chính sách Changelog & Release Notes](docs/adr/0003-changelog-policy.md).

## [Unreleased]

### Fixed (Sửa lỗi)
- **Gửi tập tin / video đính kèm thất bại với HTTP 405 ([#75](https://github.com/ctdoteam1110/ctdozlite/issues/75)):** `send_attachment` (`src/chat.rs`) chờ sự kiện điều khiển `file_done` (WebSocket `cmd 601`/`603` hoặc `lp_control`) để lấy `fileUrl` trước khi gọi `asyncfile/msg`, thay vì gửi thiếu `fileUrl` rồi rơi vào endpoint `sharefile_full` đã bị khai tử. Lỗi tải lên từng phần (chunk) nay được báo rõ thay vì bị bỏ qua.

## [0.0.28] - 2026-12-17 — Danh bạ gọn hơn, Return gửi ngay

### Danh bạ gọn hơn

- Bỏ tiêu đề lớn ở các mục Danh bạ; tìm kiếm, số lượng và các nút nằm chung một hàng ở trên cùng. Cột menu bên trái gọn hơn.

### Sửa lỗi

- **Return phải nhấn hai lần mới gửi** khi gõ tiếng Việt bằng Telex.

## [0.0.27] - 2026-12-17 — tin của Zalo có nội dung, sửa ô soạn tin

### Tin của Zalo có nội dung

- Các tin trong chat "Zalo" và tin quảng cáo từ tài khoản chính thức hiện ảnh banner và nội dung, không chỉ còn tiêu đề. **Xem đầy đủ** mở trang gốc trong một cửa sổ.

### Sửa lỗi

- **Ô soạn tin không xoá sau khi gửi** khi gõ tiếng Việt bằng Telex.
- **Thông báo "Không thực hiện được thao tác" bật lên vô cớ** do lần tự tải lời mời kết bạn bị Zalo trả lỗi.

## [0.0.26] - 2026-12-10 — ảnh nhỏ trong trích dẫn, sửa thu hồi tại chỗ

### Trả lời ảnh có ảnh nhỏ

- Khi ai đó trả lời một ảnh hoặc video, phần trích dẫn hiện ảnh nhỏ bên cạnh tên người gửi, giống Zalo. Tin trả lời cũ cũng có ảnh nếu ảnh gốc nằm trong đoạn chat đã tải.

### Sửa lỗi

- **Tin người khác thu hồi đổi tại chỗ.** Tin gốc thành "Tin nhắn đã được thu hồi" ở đúng vị trí và giờ cũ, không còn hiện thêm dòng thu hồi ở cuối đoạn chat.
- **Xem trước tệp trong tin cũ.** Bấm vào tệp (ví dụ XLSX) trong tin cũ đã lưu không còn báo "Tệp không thuộc nội dung hội thoại đã tải". Dòng "Đang chuẩn bị xem trước…" tự tắt khi tải lỗi.
- **Nhãn dán gửi từ điện thoại** không còn hiện thành mã kiểu "[^10293,21285^]" trong tin đồng bộ từ điện thoại.

## [0.0.25] - 2026-12-08 — Danh bạ Liquid Glass, tin thu hồi, video, trích dẫn ảnh

### Danh bạ kiểu Liquid Glass

- Danh sách bạn bè, nhóm và lời mời nằm trên các mảng kính mờ, hình nền chat xuyên qua phía sau. Chữ cái đầu nhóm (A, B, C…) dính ở trên khi cuộn.
- Ô tìm kiếm, nút **Tạo nhóm**, **Làm mới** và nút đổi thứ tự A–Z / Z–A là nút kính. Mỗi dòng có nút tròn để nhắn tin ngay.
- Cột bên trái có biểu tượng cho từng mục, mục đang chọn là viên kính màu nhạt. Số lời mời kết bạn hiện trong chấm đỏ.
- Trên macOS 26 dùng Liquid Glass của hệ thống; máy cũ hơn dùng nền mờ. Khi bật Giảm độ trong suốt, nền là màu đặc để dễ đọc.

### Sửa lỗi

- **Tin đã thu hồi vẫn ở đúng chỗ** trong khung chat, hiện "Tin nhắn đã được thu hồi" như Zalo. Trước đây tin thu hồi từ Zalolite biến mất khỏi khung chat.
- **Video hiện là [Video]** trong danh sách hội thoại và là thẻ video trong chat, không còn hiện là tập tin có tên lạ. Video cũ đã lưu cũng được sửa.
- **Tin trả lời một ảnh hiện phần trích dẫn** (tên người gửi và [Hình ảnh]) như trên điện thoại. Tin trả lời cũ đã lưu hiện [Tin nhắn] và vẫn bấm được để đến tin gốc.
- **Bấm vào tên được tag mở thông tin người đó** ngay lần bấm đầu, kể cả khi danh sách thành viên chưa tải xong hoặc người đó đã rời nhóm.

## [0.0.24] - 2026-12-04 — Danh bạ mới, nhãn tin nhắn thoại, sửa lỗi lời mời

### Danh bạ được làm lại

- **Lời mời kết bạn** hiện thành thẻ: tên đầy đủ, thời gian gửi, lời nhắn trong bong bóng như tin nhắn, và các nút **Đồng ý**, **Từ chối**, **Nhắn tin** ở bên dưới. Trước đây tên và lời nhắn có thể bị bóp thành một cột chữ dọc.
- Mỗi mục có tiêu đề, ô tìm và số đếm riêng, ví dụ "46 nhóm", "4 lời mời". Nút **Tạo nhóm…** chỉ hiện ở Bạn bè và Nhóm. Lời mời xếp mới nhất lên trên.
- Nhấp đúp vào một người bạn hoặc một nhóm để mở chat. Bỏ nút "Kết nối" dễ gây hiểu nhầm.
- Danh sách trống có câu hướng dẫn riêng cho từng mục.

### Sửa lỗi

- **Lời mời vào nhóm không còn báo "Zalo trả về danh sách chưa được hỗ trợ"** khi bạn không có lời mời nào.
- **Tin nhắn thoại hiện là [Tin nhắn thoại]** trong danh sách hội thoại và thông báo, không còn hiện là tập tin `.aac`. File âm thanh gửi bằng nút đính kèm giờ hiện là tập tin, không lẫn với tin thoại.
- **Không còn thanh kết bạn trong chat với tài khoản chính thức** (như zBusiness). Thu hồi lời mời kết bạn gửi đúng như Zalo PC.
- **Dòng ngày ghi kèm giờ**, ví dụ "11:35 Hôm nay". Trước đây khi hai tin cách nhau hơn 15 phút, dòng "Hôm nay" chen giữa các tin cùng ngày trông như sang ngày mới.
- Loại tin Zalolite chưa hiểu hiện là **[Tin nhắn chưa hỗ trợ, xem trên điện thoại]**, không còn hiện trống.

## [0.0.23] - 2026-12-01 — tag tên như Zalo, hiện thẻ thông báo

### Tag tên hoạt động như Zalo

- Tên được tag (`@Tên`) trong tin nhắn giờ hiện màu xanh và bấm được. Bấm vào tên để mở thông tin của người đó trong nhóm.
- Zalolite dùng vị trí tag mà Zalo gửi kèm tin, nên tô đúng cả tên viết thường hoặc tên có ký tự lạ. Trước đây Zalolite chỉ đoán theo chữ viết hoa sau `@`.
- Tag trong tin của bạn cũng dễ thấy hơn: màu xanh trên bong bóng "Xanh nhạt" và "Xám", chữ trắng có nền sáng nhẹ trên bong bóng xanh đậm. Trước đây tag trên bong bóng "Xanh nhạt" trông như chữ thường.

### Sửa lỗi

- **Thẻ thông báo của Zalo giờ thực sự hiện ra.** Ở 0.0.22, thẻ đã được làm nhưng bị chặn trước khi tới giao diện, nên tin trong hội thoại "Zalo" vẫn chỉ hiện tiêu đề.

## [0.0.22] - 2026-11-28 — Lời mời kết bạn, thông báo Zalo đầy đủ, đồng bộ đã đọc

### Mới: Lời mời kết bạn

- **Xem lời mời kết bạn bạn nhận được**, kèm lời nhắn và ngày gửi. Mở từ menu lọc ở đầu thanh bên, mục **Lời mời kết bạn**. Bấm **Chấp nhận**, **Từ chối** hoặc **Nhắn tin**.
- Khi có lời mời mới, danh sách hội thoại hiện một dòng báo. Zalo không tự báo lời mời mới cho máy tính, nên Zalolite kiểm tra lại 5 phút một lần.

### Thông báo của Zalo hiện đầy đủ

- Tin trong hội thoại "Zalo" và tin từ tài khoản chính thức giờ hiện thành thẻ như trên Zalo: ảnh lớn, tiêu đề, mô tả đầy đủ, và các bài kèm theo. Bấm vào thẻ để mở liên kết. Trước đây chỉ hiện tiêu đề hoặc `[Hình ảnh]`.

### Sửa lỗi

- **Tin đã đọc trên Zalolite không còn hiện là chưa đọc trên điện thoại.** Zalolite giờ báo "đã đọc" giống Zalo PC: báo mọi tin chưa đọc, kèm đủ thông tin của từng tin.
- **Danh bạ không còn bị Zalo tạm chặn.** Trước đây, mỗi lần đổi mục, Zalolite tải lại danh sách bạn bè và nhóm, nên Zalo báo lỗi vì có quá nhiều yêu cầu. Giờ danh sách tải lại tối đa một lần mỗi phút, hoặc ngay khi bấm **Làm mới**. Nếu Zalo vẫn giới hạn, Zalolite báo rõ là cần đợi khoảng một phút.
- Các nút trong danh sách lời mời không còn bị cắt chữ.

## [0.0.21] - 2026-11-20 — Tự động trả lời, sửa xóa hội thoại và cuộc gọi

### Mới: Tự động trả lời

Cài đặt có trang mới **Tự động trả lời**, gồm ba phần:

- **Trả lời theo từ khóa.** Tin nhắn đến có chứa từ khóa bạn đặt thì Zalolite tự gửi câu trả lời. Cách so khớp: chứa từ khóa, trùng khớp, hoặc bắt đầu bằng từ khóa. Mặc định tính năng này tắt, và tắt cho nhóm. Để không gửi dồn, mỗi cuộc trò chuyện chỉ nhận một câu trả lời trong thời gian chờ (mặc định 3 giờ). Tin cũ hiện lại sau khi kết nối lại không được trả lời. Zalolite chỉ trả lời khi đang mở trên Mac của bạn.
- **Trả lời tự động của Zalo.** Tính năng do máy chủ Zalo gửi thay bạn, dùng được cả khi tắt máy. Bạn chọn khung giờ và người nhận: mọi người, người lạ, hoặc chọn bạn bè. Zalo chỉ mở tính năng này cho tài khoản **Zalo Business**. Tài khoản thường sẽ thấy thông báo lỗi.
- **Tin nhắn hẹn giờ:** mở danh sách tin nhắn đã hẹn giờ gửi.

### Sửa lỗi

- **Xóa hội thoại không còn báo lỗi kết nối.** Yêu cầu xóa giờ gửi giống Zalo PC. Hội thoại chưa có tin nào trên máy chủ chỉ bị xóa trên máy này.
- **Gọi bằng điện thoại không còn làm Zalolite đổ chuông.** Trước đây, gọi đi bằng điện thoại làm Zalolite hiện "Cuộc gọi đến" và đổ chuông cả khi đầu bên kia đã tắt máy.
- **Bắt máy trên điện thoại thì Zalolite thôi đổ chuông.**

## [0.0.20] - 2026-11-20 — Gõ phím mượt, ảnh đại diện nét

### Mượt hơn

- **Gõ phím không còn giật.** Trước đây mỗi phím gõ làm vẽ lại cả cửa sổ: danh sách hội thoại và mọi tin nhắn đang hiện. Giờ mỗi phím chỉ vẽ lại ô soạn tin. Bản nháp ở danh sách hội thoại cập nhật khi bạn ngừng gõ.
- **Tin nhắn và video không vẽ lại theo mọi thay đổi trong ứng dụng**, nên cuộn, chuyển hội thoại và bấm nút nhẹ hơn.
- Danh sách tài khoản không còn đọc lại từ ổ đĩa liên tục.
- Khung "Tin nhắn mới" của bong bóng chat không chạy ngầm khi đang đóng.
- Cuộn chuột không còn hỏi hệ thống ở mỗi lần cuộn.

### Sửa lỗi

- **Ảnh đại diện nét như trên Zalo.** Zalolite tải ảnh đại diện gốc thay vì bản thu nhỏ.
- Gửi tin cho người không nhận tin nhắn từ người lạ: Zalolite báo đúng lý do và có nút **Gửi kết bạn**, thay vì bảo kiểm tra kết nối.

## [0.0.19] - 2026-11-19 — Bong bóng chat đầy đủ, nhiều tài khoản, xóa cho cả nhóm

### Mới

- **Bong bóng chat làm lại.**
  - Biểu tượng Zalolite luôn nằm ở mép màn hình, kèm số tin chưa đọc. Bấm vào để mở **Tin nhắn mới**: gõ tên người hoặc nhóm rồi chọn để chat ngay.
  - Khung chat nhỏ là một cuộc trò chuyện đầy đủ như cửa sổ chính: bình chọn, ảnh, video, nhãn dán, gửi tệp, menu chuột phải.
  - Bấm ra ngoài hoặc nhấn Esc để thu khung lại.
  - Bật ở Cài đặt → Chung → Chạy nền.
- **Số tin chưa đọc của tài khoản khác.** Khi dùng nhiều tài khoản, Zalolite kiểm tra tin mới của các tài khoản còn lại khoảng 3 phút một lần. Số chưa đọc hiện ở menu tài khoản và chấm đỏ trên ảnh đại diện.
- **Thanh tài khoản** phía trên danh sách hội thoại để chuyển tài khoản bằng một cú bấm. Bật ở Cài đặt → Tài khoản & khóa (mặc định tắt).
- **Quản trị viên xóa tin cho cả nhóm.** Trưởng hoặc phó nhóm chuột phải vào tin của thành viên → **Xóa cho cả nhóm**.
- **Video phát ngay trong khung chat**, đúng tỷ lệ (video dọc hiện dọc), có nút mở cửa sổ lớn.
- **Bấm vào @tag hoặc thành viên nhóm** để xem thẻ thông tin của người đó. Thẻ thông tin cao hơn và không còn bị cắt.

### Sửa lỗi

- "Xóa ở phía tôi" trong nhóm không còn báo lỗi.
- "Gửi kết bạn" không có lời nhắn không còn báo "Thông tin nhập phải là văn bản".
- "Sao chép ảnh" chép thẳng vào bộ nhớ tạm, không còn bắt chọn thư mục.
- Chuyển tài khoản hiện màn hình "Đang chuyển sang…" thay vì màn hình quét mã QR.
- Nút ✕ trên bong bóng chat bấm được.
- Cửa sổ Cài đặt kéo giãn được.

### Thay đổi

- Bỏ nút thả cảm xúc nhanh; thả cảm xúc bằng chuột phải như trước.
- Mở khóa có chuyển cảnh mượt: ổ khóa bật mở, màn hình khóa tan dần.

## [0.0.18] - 2026-11-19 — Cảm xúc hiện trên điện thoại, thả nhanh và màu bong bóng

### Sửa lỗi

- **Cảm xúc giờ hiện trên điện thoại.** Trước đây Zalolite gửi cảm xúc kèm sai mã tin, nên máy chủ Zalo nhận nhưng không gắn vào tin nào và người khác không thấy. Giờ cảm xúc được gửi đúng như Zalo PC.
- **Thả một cảm xúc không còn hiện thành hai người.** Danh sách người thả cảm xúc không còn dòng "Thành viên" thừa cạnh "Bạn", và số đếm đã đúng.

### Mới

- **Thả cảm xúc nhanh.** Rê chuột lên tin nhắn thì cạnh bong bóng hiện nút 👍. Bấm là thả 👍; rê lên nút để chọn ❤️ 😆 😮 😢 😡. Chọn lại đúng cảm xúc đang thả để gỡ. Không cần chuột phải nữa.
- **Màu bong bóng tin của bạn.** Cài đặt → Giao diện → Bong bóng tin nhắn: **Xanh dịu** (mặc định), **Màu hệ thống**, **Xanh nhạt** hoặc **Xám**. Màu mặc định mới đậm và dịu hơn, đỡ chói khi dùng chế độ tối. Màu áp dụng cho khung chat, bong bóng chat nổi và tin thoại.

## [0.0.17] - 2026-11-19 — Bong bóng chat, bình chọn và nhắc tên

### Mới

- **Bong bóng chat.** Khi bạn đang ở ứng dụng khác mà có tin mới, người gửi hiện thành bong bóng ở mép màn hình. Bong bóng có số tin chưa đọc, nhún nhẹ khi có tin và kèm một dòng xem trước. Bấm vào để mở khung chat nhỏ và trả lời ngay. Kéo để đổi mép, chuột phải để đóng. Bật/tắt ở Cài đặt → Chung → Chạy nền. Có thể mở bong bóng cho bất kỳ hội thoại nào: chuột phải vào hội thoại → **Mở bong bóng chat**.
- **Bình chọn trong nhóm.** Chuỗi thông báo "Có thành viên tham gia cuộc bình chọn" được gộp thành một thẻ bình chọn có câu hỏi, các lựa chọn, số phiếu và nút **Bình chọn** / **Đổi bình chọn**.
- **Nhắc tên thật bằng @.** Chọn tên trong gợi ý khi gõ `@` thì người đó nhận thông báo như trên Zalo; **@All** nhắc cả nhóm.
- **Ảnh gửi cùng lúc gộp thành lưới**, giống Zalo.

### Sửa lỗi

- Chuyển tiếp ảnh, video và tệp giờ gửi đúng tệp. Trước đây người nhận chỉ thấy chữ "[Hình ảnh]".
- Ảnh trong tin có cảm xúc hoặc trả lời không còn lệch khỏi mép bong bóng.
- Ảnh nét hơn: ảnh trong khung chat hiển thị với độ phân giải gấp đôi, và trình xem ảnh mở được ảnh lớn. Zalo giữ ảnh ở tối đa 2560 px, Zalolite hiển thị đúng mức đó.
- Nút "thích nhanh" của Zalo (`/-strong`) và các mã biểu tượng khác hiện thành emoji 👍 ❤️ 😆…
- Ô tìm kiếm trên thanh công cụ giờ là ô bấm được ngay; Cài đặt tìm được "bong bóng chat", "chạy nền"…

## [0.0.16] - 2026-11-18 — macOS Apple Silicon và Intel, thêm bản macOS 13

### Mới

- **Bản riêng cho macOS 13 Ventura.** Mac chưa lên được macOS 14 giờ cũng dùng được Zalolite: tải tệp có chữ **macos13** (`Zalolite-0.0.16-macos13-universal.dmg`). Bản này cũng chạy trên cả Mac Apple Silicon và Mac Intel, có đủ các tính năng chính: Trợ lý AI, khóa nhanh, Ưu tiên/Khác, cỡ chữ, cập nhật tự động.
- **Mỗi bản tự cập nhật đúng bản của mình.** Bản macOS 13 chỉ nhận bản cập nhật macOS 13, bản thường chỉ nhận bản thường; không có chuyện cài nhầm.

### Khác biệt nhỏ của bản macOS 13

Một vài hiệu ứng chỉ có từ macOS 14 được lược bỏ: hiệu ứng nảy khi thả cảm xúc, hiệu ứng đổi biểu tượng phát/dừng của tin nhắn thoại. Nút kết bạn có góc bo thay vì bo tròn hai đầu; màn hình trống ("Không có kết quả"…) có cách trình bày hơi khác.

## [0.0.15] - 2026-11-18 — macOS Apple Silicon và Intel

### Mới

- **Trợ lý AI.** Cho Codex, Claude Code hoặc Claude Desktop trên máy đọc những hội thoại bạn chọn, rồi hỏi như "liệt kê việc tôi đã nhận mà chưa xong trong nhóm Kinh doanh 3 ngày qua". Tắt theo mặc định, chỉ đọc, không gửi được tin nhắn; tắt là dừng ngay. Bật ở Cài đặt → Trợ lý AI. Xem [hướng dẫn cài đặt](https://github.com/lebad280324/zalolite/blob/main/docs/TRO_LY_AI.md).
- **Nút khóa nhanh.** Nút ⏻ trên thanh công cụ khóa Zalolite ngay; mở lại bằng Touch ID hoặc mật khẩu máy.
- **Hình nền màn hình khóa.** Cài đặt → Tài khoản & khóa: dùng hình nền trò chuyện hoặc ảnh của bạn, chỉnh độ tối tùy ý. Màn hình khóa mới phủ kín cửa sổ, ẩn thanh công cụ và tiêu đề hội thoại.

### Thay đổi

- **Ưu tiên / Khác tắt theo mặc định.** Danh sách hội thoại trở lại một danh sách chung; bật lại ở Cài đặt → Tin nhắn → "Tách Ưu tiên và Khác".
- **Thẻ ảnh kèm chữ gọn hơn.** Ảnh phủ kín và tràn sát mép bong bóng, chú thích nằm gọn trong bề rộng của ảnh, không còn khoảng trống hai bên.
- **Tên được @tag** cùng cỡ và độ đậm với chữ xung quanh, chỉ khác màu.

## [0.0.14] - 2026-11-17 — macOS Apple Silicon và Intel

### Mới

- **Ưu tiên và Khác, giống Zalo.** Danh sách hội thoại có hai tab "Ưu tiên | Khác" ngay phía trên, kèm chấm đỏ khi tab kia còn tin chưa đọc. Cách chia lấy từ chính tài khoản Zalo của bạn, nên giống hệt trên điện thoại và Zalo PC. Nhấp chuột phải vào hội thoại để chuyển qua lại; thay đổi cũng hiện trên điện thoại. Tìm kiếm luôn tìm trong cả hai tab. Có thể tắt ở Cài đặt → Tin nhắn.
- **Chọn lúc khởi động lại khi cập nhật.** Bản mới được tải và kiểm tra xong sẽ hỏi **Khởi động lại** hoặc **Để sau**; chọn Để sau thì bản mới được cài khi bạn thoát Zalolite. Áp dụng từ lần cập nhật sau 0.0.14.
- **Cỡ chữ tin nhắn.** Cài đặt → Giao diện → Cỡ chữ: Nhỏ, Vừa, Lớn, Rất lớn. Áp dụng ngay cho nội dung tin nhắn, trích dẫn và ô soạn tin.

## [0.0.13] - 2026-11-17 — macOS Apple Silicon và Intel

### Sửa lỗi

- **Nhập bản sao lưu Zalo PC (`.zl.zip`) không còn báo "Chưa tìm được khóa xuất dữ liệu phù hợp".** Zalolite tự lấy khóa xuất dữ liệu của tài khoản từ Zalo, kiểm tra khóa với tệp trước khi nhập, rồi ghi nhớ cho lần sau. Không cần cài Zalo PC trên máy đang dùng Zalolite. Nếu vẫn không mở được, thông báo sẽ nói rõ tệp không thuộc tài khoản đang đăng nhập hoặc chưa xuất xong.

### Mới

- **Nút Cập nhật trên thanh công cụ.** Khi có bản mới, một nút "Cập nhật" hiện cạnh ảnh đại diện. Bấm vào để xem có gì mới và cài ngay, có thanh tiến độ.
- **Đồng bộ tin nhắn từ điện thoại được làm lại** theo cách của Zalo PC: Zalolite xin lần lượt từng nhóm hội thoại thay vì một yêu cầu chung, nhận đủ các gói dữ liệu và xếp tin vào đúng cuộc trò chuyện. Mỗi bước được ghi vào nhật ký chẩn đoán `phone_sync.log` (không chứa khóa, liên kết hay nội dung tin).

## [0.0.12] - 2026-11-17 — macOS Apple Silicon và Intel

### Mới

- **Chạy được trên Mac Intel.** Zalolite nay là ứng dụng Universal: một gói duy nhất chạy trên cả Mac Apple Silicon và Mac Intel, macOS tự chọn mã máy đúng với chip khi mở. Không cần chọn bản, hiệu năng như bản riêng cho từng chip.
- Trình cập nhật ưu tiên gói Universal, không bao giờ tải gói của chip khác, và kiểm tra gói có chạy được trên chip của máy trước khi cài.

## [0.0.11] - 2026-11-17 — macOS Apple Silicon

### Mới

- **Cập nhật phần mềm ngay trong ứng dụng.** Cài đặt → Cập nhật phần mềm (hoặc menu Zalolite → Kiểm tra cập nhật…) cho biết có bản mới, hiện phần "Có gì mới" và nút **Tải và cài đặt**. Gói tải về được đối chiếu SHA-256 và chữ ký trước khi cài; Zalolite tự thay bản cũ rồi mở lại. Ứng dụng tự kiểm tra mỗi ngày một lần, có thể tắt.

### Sửa lỗi

- Tin nhắn bạn **Xóa ở phía tôi** trên điện thoại nay cũng biến mất trong Zalolite, thay vì để lại một bong bóng trống "Loại tin này chưa hiển thị được". Bong bóng trống do bản cũ để lại được tự dọn khi mở ứng dụng.
- Dòng "Loại tin này chưa hiển thị được" không còn bị giờ gửi đè lên.
- Biên dịch được với Swift 6.2.

## [0.0.10] - 2026-11-16 — macOS Apple Silicon

Repo độc lập: https://github.com/lebad280324/zalolite.

Giao diện SwiftUI/AppKit với Liquid Glass, đi cùng worker Rust riêng.

- Hội thoại, tìm kiếm, trả lời, ảnh/tệp, nhãn dán và thông tin hội thoại trên giao diện native.
- Lịch sử phân trang, bộ vẽ tin nhắn AppKit/CoreText và nhập bản sao lưu Zalo PC.
- Bổ sung xử lý trạng thái chưa đọc, thông báo, cảm xúc, ghim, biệt danh và nhiều tài khoản.

## [0.0.7] - 2026-11-03

### Fixed (Sửa lỗi & Tinh chỉnh giao diện)
- **Sửa lỗi gõ tiếng Việt Telex trên macOS bị nuốt dấu cách & lỗi phím Enter ([#71](https://github.com/ctdoteam1110/ctdozlite/issues/71)):** Bảo toàn ký tự khoảng trắng (`" "`) trong sự kiện `Event::Ime(ImeEvent::Commit(" "))` của macOS NSTextInputClient/egui trước đây bị lọc nhầm bởi `.is_empty()`, đồng thời gắn cờ `ime_Preedit_active` để phím `Enter` chỉ xác nhận từ đang gõ dấu thay vì gửi tin nhắn sớm.
- **Hiển thị trực tiếp ảnh trong hội thoại & Trình xem ảnh tích hợp ([#72](https://github.com/ctdoteam1110/ctdozlite/issues/72)):** Phóng to khung hiển thị ảnh trực tiếp trong bong bóng chat lên tối đa `340x320`, tự động ẩn chuỗi URL CDN thô (`https://...zdn.vn/...`) khi đã có ảnh đính kèm, và chuyển toàn bộ thao tác bấm vào ảnh hoặc liên kết ảnh sang mở `ImageViewerModal` ngay trong ứng dụng (hỗ trợ phóng to/thu nhỏ, sao chép ảnh vào clipboard và lưu về máy).
- **Tự động kích hoạt đồng bộ tin nhắn từ điện thoại ngay khi đăng nhập ([#73](https://github.com/ctdoteam1110/ctdozlite/issues/73)):** Tự động khởi chạy đồng bộ lịch sử đám mây kèm gửi gói yêu cầu WebSocket `cmd 12000` & `cmd 12888` tới điện thoại ngay sau khi đăng nhập QR/Mật khẩu hoặc khôi phục phiên mà không cần bấm nút thủ công.
- **Tải tệp đính kèm trực tiếp & giữ nguyên tên file gốc của người gửi ([#74](https://github.com/ctdoteam1110/ctdozlite/issues/74)):** Sửa thứ tự trích xuất tên tệp trong `parse_chat_message` (`src/chat.rs`) ưu tiên trường `title` trước `href` để không bao giờ lấy nhầm đường dẫn endpoint `renewMedia.doc` của Zalo CDN, đồng thời tải trực tiếp tệp về thư mục `Downloads` với đúng tên gốc của người gửi thay vì mở trình duyệt ngoài.

## [0.0.6] - 2026-11-02

### Added (Tính năng mới & Cập nhật)
- **Trang Danh bạ chuẩn Zalo PC (`src/gui/modals.rs`, `src/gui/workspace.rs`):** Hợp nhất hai nút Cá nhân và Nhóm chat trên thanh điều hướng trái thành mục **Danh bạ** duy nhất với 4 phân mục chuẩn Zalo Desktop (*Danh sách bạn bè*, *Danh sách nhóm và cộng đồng*, *Lời mời kết bạn*, *Lời mời vào nhóm và cộng đồng*), hỗ trợ gom nhóm theo chữ cái đầu (`A–Z`), tìm kiếm và lọc nhanh.
- **Khôi phục gói nhãn dán động "Mèo Ami Bụng Bự (GIF)" (`src/gui/stickers.rs`, `src/assets/ami_fat_cat/`):** Tích hợp bộ 15 sticker GIF động trong bảng chọn nhãn dán và hỗ trợ gửi/hiển thị trực tiếp dưới dạng ảnh động mượt mà.
- **Hiển thị văn bản định dạng giàu (Markdown & Zalo RTF `textProperties`) (`src/chat.rs`, `src/gui/messages.rs`):** Giải mã định dạng `styles` trong `params.textProperties` của Zalo PC/Mobile và hỗ trợ hiển thị trực tiếp **in đậm**, *in nghiêng*, ~~gạch ngang~~, `inline code`, khối mã (`code block`), trích dẫn (`blockquote`), tiêu đề và danh sách ngay trong bong bóng tin nhắn.
- **Đồng bộ trạng thái tắt thông báo (Mute) hai chiều ([#67](https://github.com/ctdoteam1110/ctdozlite/issues/67)), Đồng bộ tin nhắn từ điện thoại ([#68](https://github.com/ctdoteam1110/ctdozlite/issues/68)) & Hỗ trợ Đa tài khoản / Proxy ([#64](https://github.com/ctdoteam1110/ctdozlite/issues/64)).**

### Fixed (Sửa lỗi & Tinh chỉnh giao diện)
- **Cải tiến khung nhập tin nhắn đa dòng (`src/gui/workspace.rs`):** Tự động mở rộng chiều cao từ 1 lên tối đa 5 dòng (`34px` → `114px`) khi nhấn `Shift + Enter`, từ dòng thứ 6 trở đi tự cuộn dọc bên trong và khóa cứng chiều ngang để không bao giờ đẩy lệch cụm nút `🕒` và `Gửi`.
- **Thiết kế lại hộp thoại Hẹn giờ gửi tin nhắn & Nhắc hẹn (`src/gui/modals.rs`):** Chuyển sang thẻ nổi bo góc hiện đại có màn mờ nền (`backdrop`), lưới 4 nút chọn nhanh cân đối và băng thông báo vàng hổ phách độ tương phản cao.

## [0.0.5] - 2026-11-02

### Fixed (Sửa lỗi)
- **Sửa triệt để lỗi gộp nhầm/nhảy sai hội thoại khi tên Zalo trùng nhau ([#63](https://github.com/ctdoteam1110/ctdozlite/issues/63)):** Tách biệt hoàn toàn định danh theo `thread_id` thực tế trong `threads_represent_same_contact` (`src/chat.rs`), khôi phục lựa chọn hội thoại theo `t.id == prev.id` (`src/gui.rs`), giới hạn ánh xạ tên trong SQLite `hydrate_threads` (`src/store.rs`) chỉ cho `"Cloud của tôi"`, và ưu tiên `partner_id` khi tra cứu avatar cuộc gọi.
- **Sửa lỗi khởi tạo & kiểm tra gói cài đặt macOS native helpers ([#58](https://github.com/ctdoteam1110/ctdozlite/issues/58), [#20](https://github.com/ctdoteam1110/ctdozlite/issues/20)):** Xác thực kiến trúc `arm64`/`x86_64`/Universal và chữ ký ad-hoc cho `ctdozlite.app` trước khi đóng gói `.dmg`.
- **Mạng & Failover đa máy chủ tự động ([#27](https://github.com/ctdoteam1110/ctdozlite/issues/27)):** Tự động chuyển tiếp qua danh sách máy chủ dự phòng cho từng dịch vụ (`friend`, `group`, `group_poll`, `chat`, `msg`, `conversation`, `profile`) khi gặp lỗi kết nối hoặc HTTP 404/5xx.
- **Làm mới hội thoại minh bạch ([#23](https://github.com/ctdoteam1110/ctdozlite/issues/23)):** Đổi nhãn nút "Đã đồng bộ đám mây" trong hồ sơ thành "Làm mới hội thoại" và hiển thị chính xác số hội thoại/tin nhắn mới hoặc thông báo lỗi mạng thực tế.

### Added (Tính năng mới & Cập nhật)
- **Tự động kiểm tra, thông báo & cập nhật trực tiếp qua GitHub Releases API:** Tự động truy vấn `https://api.github.com/repos/ctdoteam1110/ctdozlite/releases/latest` khi khởi động và định kỳ mỗi 30 phút, gửi thông báo hệ điều hành (macOS Notification Center / Linux `notify-send` / Windows PowerShell toast), hiển thị thanh thông báo nổi và hộp thoại chi tiết danh sách sửa lỗi/cập nhật kèm nút **Cập nhật tự động ngay** (xác thực `SHA256SUMS.txt` + chữ ký số).
- **Hẹn giờ gửi tin nhắn & Nhắc hẹn ([#38](https://github.com/ctdoteam1110/ctdozlite/issues/38), [#24](https://github.com/ctdoteam1110/ctdozlite/issues/24)):** Bổ sung bảng `scheduled_messages` trong SQLite, bộ điều phối nền kiểm tra mỗi 2 giây trong worker, nút `🕒` cạnh ô nhập tin nhắn và hộp thoại quản lý tin nhắn hẹn giờ (`+15m`, `+1h`, `18:00 hôm nay`, `08:00 ngày mai` hoặc `YYYY-MM-DD HH:MM`).
- **REST API, MCP Server & Auto-Reply ([#35](https://github.com/ctdoteam1110/ctdozlite/issues/35)):**
  - Máy chủ MCP chuẩn JSON-RPC 2.0 qua `--mcp` (stdio) và `POST /api/v1/mcp` (`list_threads`, `get_messages`, `search_messages`, `send_message`, `schedule_message`, `list_scheduled`, `cancel_scheduled`, `list_autoreply_rules`).
  - Máy chủ HTTP REST API cục bộ (`127.0.0.1`) qua `--api-port <PORT>` hoặc `CTDOZLITE_API_PORT`.
  - Bộ quy tắc tự động trả lời (`autoreply_rules.json`) quản lý trực tiếp trong **Cài đặt → Tiện ích**.
- **Nhập (Migrate) lịch sử tin nhắn từ thư mục/máy khác ([#9](https://github.com/ctdoteam1110/ctdozlite/issues/9)):** Hỗ trợ gộp dữ liệu lịch sử từ file `.db`/`.sqlite`, `.json`/`.jsonl` hoặc toàn bộ thư mục vào `zalo_history.db` một cách idempotent.
- **Tùy biến Theme & Sticker Pack bằng JSON ([#7](https://github.com/ctdoteam1110/ctdozlite/issues/7)):** Hỗ trợ xuất/nạp bảng màu `theme.json` và bộ nhãn dán `custom_stickers.json` ngay trong **Cài đặt → Giao diện**.
- **Menu chuột phải quản lý hội thoại ([#5](https://github.com/ctdoteam1110/ctdozlite/issues/5), [#24](https://github.com/ctdoteam1110/ctdozlite/issues/24)):** Hỗ trợ Ghim/Bỏ ghim, Tắt/Bật thông báo, Ẩn/Hiện hội thoại, Hẹn giờ gửi tin nhắn và Xoá lịch sử cuộc trò chuyện.
- **Đóng gói cục bộ ([#15](https://github.com/ctdoteam1110/ctdozlite/issues/15)), Phân loại Release Notes ([#14](https://github.com/ctdoteam1110/ctdozlite/issues/14)) & Tối ưu CI ([#17](https://github.com/ctdoteam1110/ctdozlite/issues/17), [#13](https://github.com/ctdoteam1110/ctdozlite/issues/13), [#12](https://github.com/ctdoteam1110/ctdozlite/issues/12), [#10](https://github.com/ctdoteam1110/ctdozlite/issues/10)):** Thêm `packaging/package-local.sh`, `packaging/package-local.ps1`, `.github/release.yml`, manifest `latest.json` kèm SHA-256 và bộ test giao thức giải mã (`#19`, `#16`).

## [0.0.3] - 2026-04-19

### Added
- Đồng bộ lịch sử phân trang có lưu trạng thái (`src/history_sync.rs`) và giải mã gói sao lưu lịch sử Zalo PC (`src/history_backup.rs`).
- Trình tự cập nhật an toàn có kiểm tra mã băm SHA-256 và chữ ký tệp thực thi (`src/updater.rs`).
- Hỗ trợ tùy chọn `--data-dir` và biến môi trường `CTDOZLITE_DATA_DIR` (`src/paths.rs`).
