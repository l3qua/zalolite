import SwiftUI
import NativeBridge

/// Matches the flat inline markers accepted by the Rust textProperties encoder.
enum MessageTypography {
    private final class Entry:NSObject {let value:AttributedString;init(_ value:AttributedString){self.value=value}}
    private static let expression=try? NSRegularExpression(pattern:#"(\*\*|__|~~|\*)(.+?)\1"#)
    private static let cache:NSCache<NSString,Entry> = {let cache=NSCache<NSString,Entry>();cache.countLimit=2000;cache.totalCostLimit=4*1024*1024;return cache}()
    static func inline(_ text:String)->AttributedString {
        if let cached=cache.object(forKey:text as NSString){return cached.value}
        guard let pattern=expression else{return AttributedString(text)}
        let source=text as NSString
        var result=AttributedString(),offset=0
        for match in pattern.matches(in:text,range:NSRange(location:0,length:source.length)) {
            result += AttributedString(source.substring(with:NSRange(location:offset,length:match.range.location-offset)))
            var run=AttributedString(source.substring(with:match.range(at:2)))
            switch source.substring(with:match.range(at:1)) {
            case "**":run.font = .system(size:MessageTextSize.size(14),weight:.bold)
            case "*":run.font = .system(size:MessageTextSize.size(14)).italic()
            case "__":run.underlineStyle = Text.LineStyle(pattern:.solid)
            case "~~":run.strikethroughStyle = Text.LineStyle(pattern:.solid)
            default:break
            }
            result += run;offset=match.range.location+match.range.length
        }
        result += AttributedString(source.substring(from:offset))
        cache.setObject(Entry(result),forKey:text as NSString,cost:text.utf8.count*4)
        return result
    }

    /// "@All" and "@Name Surname" tags, for messages that arrive without Zalo's tag offsets: an at sign
    /// followed by up to four capitalised words.
    private static let mentionPattern = try? NSRegularExpression(pattern: #"(?<![\p{L}\p{N}])@(?:All\b|[\p{Lu}][\p{L}\p{M}]*(?:[ \u00A0][\p{Lu}][\p{L}\p{M}]*){0,3})"#)

    static func hasMention(_ text: String) -> Bool {
        guard text.contains("@"), let mentionPattern else { return false }
        return mentionPattern.firstMatch(in: text, range: NSRange(location: 0, length: (text as NSString).length)) != nil
    }

    static func hasMention(_ message: MessageSnapshot) -> Bool {
        !tagRanges(message.text, tags: message.mentions).isEmpty || hasMention(message.text)
    }

    /// Links on tagged names use this scheme. The path is `id=<uid>` when Zalo named the member,
    /// otherwise the name without "@".
    static let mentionScheme = "zalolite-mention"
    static let mentionIDPrefix = "id="

    /// The ID and name in a tag link path built by `withMentions` ("id=<uid>:<name>").
    static func taggedPerson(_ path: String) -> (uid: String, name: String)? {
        guard path.hasPrefix(mentionIDPrefix) else { return nil }
        let rest = path.dropFirst(mentionIDPrefix.count)
        let uid = String(rest.prefix { $0 != ":" })
        guard !uid.isEmpty, uid.allSatisfy(\.isNumber) else { return nil }
        return (uid, rest.count > uid.count ? String(rest.dropFirst(uid.count + 1)) : "")
    }

    /// Tag text and member ID from Zalo's UTF-16 offsets; tags outside the text or not starting with
    /// "@" are skipped, since an edited or re-encoded text no longer lines up.
    static func tagRanges(_ text: String, tags: [MessageMention]) -> [(name: String, uid: String)] {
        let source = text as NSString
        return tags.sorted { $0.pos < $1.pos }.compactMap { tag in
            guard tag.pos >= 0, tag.len > 1, tag.pos + tag.len <= source.length else { return nil }
            let name = source.substring(with: NSRange(location: tag.pos, length: tag.len))
            return name.hasPrefix("@") ? (name, tag.uid) : nil
        }
    }

    /// Tag colour on a bubble: the accent on incoming and light bubbles, as Zalo draws it; on the
    /// saturated blue bubbles the text colour with a soft highlight.
    static func tagColor(outgoing: Bool) -> (Color, Color?) {
        guard outgoing else { return (.accentColor, nil) }
        switch OutgoingBubble.current {
        case .light, .gray: return (.accentColor, nil)
        case .soft, .system: return (OutgoingBubble.current.textColor, Color.white.opacity(0.22))
        }
    }

    /// Message text with tagged names set apart from the words around them. `tagText` is the text
    /// Zalo's offsets count in, when `text` is a caption cut from it.
    static func withMentions(_ text: String, tags: [MessageMention] = [], tagText: String? = nil, outgoing: Bool) -> AttributedString {
        var result = inline(text)
        let plain = String(result.characters)
        let source = plain as NSString
        var found: [(range: NSRange, path: String)] = []
        var from = 0
        for tag in tagRanges(tagText ?? text, tags: tags) {
            let place = source.range(of: tag.name, range: NSRange(location: from, length: source.length - from))
            guard place.location != NSNotFound else { continue }
            let name = String(tag.name.dropFirst())
            // "id=<uid>:<name>": the card opens from the ID and shows the name while it loads.
            found.append((place, tag.uid == "-1" || tag.uid.isEmpty ? name : mentionIDPrefix + tag.uid + ":" + name))
            from = place.location + place.length
        }
        if found.isEmpty, hasMention(text), let mentionPattern {
            found = mentionPattern.matches(in: plain, range: NSRange(location: 0, length: source.length)).map {
                ($0.range, String(source.substring(with: $0.range).dropFirst()))
            }
        }
        let (color, highlight) = tagColor(outgoing: outgoing)
        for tag in found.reversed() {
            guard let range = Range(tag.range, in: plain),
                  let lower = AttributedString.Index(range.lowerBound, within: result),
                  let upper = AttributedString.Index(range.upperBound, within: result) else { continue }
            // Same size and weight as the words around it; colour sets the tag apart.
            result[lower..<upper].foregroundColor = color
            if let highlight { result[lower..<upper].backgroundColor = highlight }
            // A click opens the tagged person's profile (handled by the row's openURL action).
            var components = URLComponents(); components.scheme = mentionScheme; components.path = tag.path
            if let url = components.url { result[lower..<upper].link = url }
        }
        return result
    }
}
