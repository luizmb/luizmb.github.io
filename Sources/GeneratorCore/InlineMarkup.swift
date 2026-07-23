import CoreFP

/// Splits text on backtick pairs, alternating plain (escaped) text and inline `code` spans —
/// a deliberately tiny subset of Markdown, not a general parser. An unmatched trailing
/// backtick swallows the rest of the text into a code span rather than erroring; acceptable
/// for hand-authored articles, not for untrusted input.
func parseInline(_ text: String) -> HTML {
    mconcat(
        text.components(separatedBy: "`").enumerated().map { index, segment in
            index.isMultiple(of: 2) ? .text(segment) : code(.text(segment))
        }
    )
}
