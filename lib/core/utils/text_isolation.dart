/// Wraps [text] in Unicode isolates (FSI … PDI) so it is laid out on its own
/// inside a paragraph of the other direction.
///
/// Without this, a name like "Sarah M." inside the Arabic UI loses its dot to
/// the wrong end, and an Arabic name inside the English UI gets its
/// punctuation moved the same way.
String isolate(String text) => '\u2068$text\u2069';
