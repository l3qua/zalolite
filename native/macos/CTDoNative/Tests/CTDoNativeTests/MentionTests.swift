import XCTest
import NativeBridge
@testable import CTDoNative

final class MentionTests: XCTestCase {
    func testTaggedNamesAreRecognisedButEmailsAreNot() {
        XCTAssertTrue(MessageTypography.hasMention("Đề nghị @Lê Bá quay lại tắt quạt"))
        XCTAssertTrue(MessageTypography.hasMention("@All tất cả các bạn"))
        XCTAssertFalse(MessageTypography.hasMention("gửi vào it@anphat.vn nhé"))
        XCTAssertFalse(MessageTypography.hasMention("giá @ 20k"))
    }
    func testMentionIsStyledApartFromTheRest() {
        let styled = MessageTypography.withMentions("Nhờ @Thu Hương xem", outgoing: false)
        let tagged = styled.runs.filter { $0.foregroundColor != nil }.map { String(styled[$0.range].characters) }
        XCTAssertEqual(tagged, ["@Thu Hương"])
    }

    func testChosenTagsBecomeUTF16RangesAndEditedOnesAreDropped() {
        let chosen = [ComposerMention(uid: "111", name: "Hà Mây"), ComposerMention(uid: "-1", name: "All"),
                      ComposerMention(uid: "222", name: "Đã Xóa")]
        let ranges = ComposerAssistText.mentionRanges("Chào @Hà Mây 👋 @All nhé", chosen: chosen)
        XCTAssertEqual(ranges.map(\.uid), ["111", "-1"])
        XCTAssertEqual(ranges.map(\.pos), [5, 16])   // the emoji counts as two UTF-16 units
        XCTAssertEqual(ranges.map(\.len), [7, 4])
    }
    func testTheSameNameTaggedTwiceUsesBothPlaces() {
        let chosen = [ComposerMention(uid: "1", name: "An"), ComposerMention(uid: "1", name: "An")]
        XCTAssertEqual(ComposerAssistText.mentionRanges("@An và @An", chosen: chosen).map(\.pos), [0, 7])
    }

    func testTaggedNamesLinkToTheNameWithoutAt() {
        let styled = MessageTypography.withMentions("Nhờ @Huyền Phạm xem", outgoing: false)
        let links = styled.runs.compactMap { $0.link }
        XCTAssertEqual(links.map(\.scheme), [MessageTypography.mentionScheme])
        XCTAssertEqual(links.map(\.path), ["Huyền Phạm"])
    }

    func testZaloOffsetsTagNamesTheRegexWouldMiss() {
        // Lower-case names and an emoji before the tag: offsets count UTF-16 units.
        let text = "👋 @phương cô ơi"
        let tags = [MessageMention(uid: "42", pos: 3, len: 7)]
        let styled = MessageTypography.withMentions(text, tags: tags, outgoing: false)
        let tagged = styled.runs.filter { $0.link != nil }.map { String(styled[$0.range].characters) }
        XCTAssertEqual(tagged, ["@phương"])
        XCTAssertEqual(styled.runs.compactMap { $0.link }.map(\.path), ["id=42:phương"])
    }

    func testTagLinksCarryTheIDAndName() {
        XCTAssertEqual(MessageTypography.taggedPerson("id=42:Voi Coi")?.uid, "42")
        XCTAssertEqual(MessageTypography.taggedPerson("id=42:Voi: Coi")?.name, "Voi: Coi")
        XCTAssertEqual(MessageTypography.taggedPerson("id=42")?.name, "")
        XCTAssertNil(MessageTypography.taggedPerson("Huyền Phạm"))
        XCTAssertNil(MessageTypography.taggedPerson("id=ab:x"))
    }

    func testOffsetsThatDoNotLineUpFallBackToNames() {
        let tags = [MessageMention(uid: "42", pos: 0, len: 3), MessageMention(uid: "7", pos: 50, len: 3)]
        XCTAssertTrue(MessageTypography.tagRanges("Chào @An", tags: tags).isEmpty)
        let styled = MessageTypography.withMentions("Chào @An", tags: tags, outgoing: false)
        XCTAssertEqual(styled.runs.compactMap { $0.link }.map(\.path), ["An"])
    }

    func testTagsOnLightOutgoingBubblesUseTheAccent() {
        let previous = UserDefaults.standard.string(forKey: OutgoingBubble.key)
        defer { UserDefaults.standard.set(previous, forKey: OutgoingBubble.key) }
        UserDefaults.standard.set(OutgoingBubble.light.rawValue, forKey: OutgoingBubble.key)
        XCTAssertEqual(MessageTypography.tagColor(outgoing: true).0, .accentColor)
        UserDefaults.standard.set(OutgoingBubble.soft.rawValue, forKey: OutgoingBubble.key)
        XCTAssertNotNil(MessageTypography.tagColor(outgoing: true).1)
    }
}
