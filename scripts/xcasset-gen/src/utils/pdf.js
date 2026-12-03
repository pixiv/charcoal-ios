// Figma embeds the export time into PDF metadata, which makes every export
// differ even when the icon itself is unchanged. Replace those timestamps
// with a fixed epoch value so that the output is deterministic.
//
// Each digit is replaced in place (the length never changes), so the xref
// byte offsets in the PDF stay valid without rewriting the file structure.

const EPOCH_DIGITS = '19700101000000'

function normalizeDigits(value) {
  let index = 0
  return value.replace(/[0-9]/g, () => EPOCH_DIGITS[index++] ?? '0')
}

// XMP: <xmp:CreateDate>2026-11-24T06:56:08Z</xmp:CreateDate>
const XMP_DATE_PATTERN =
  /(<xmp:(CreateDate|ModifyDate|MetadataDate)>)([^<]*)(<\/xmp:\2>)/g

// Info dictionary: /CreationDate (D\07220261124065608Z)
// `\072` is an octal escape for ':' and must not be touched.
const INFO_DATE_PATTERN =
  /(\/(?:CreationDate|ModDate)\s*\((?:D(?::|\\072))?)([^)]*)(\))/g

export function normalizePDFTimestamps(buffer) {
  // latin1 maps each byte to one char, so binary streams round-trip intact.
  const source = buffer.toString('latin1')
  const normalized = source
    .replace(XMP_DATE_PATTERN, (_, open, _name, value, close) => open + normalizeDigits(value) + close)
    .replace(INFO_DATE_PATTERN, (_, open, value, close) => open + normalizeDigits(value) + close)

  const result = Buffer.from(normalized, 'latin1')
  if (result.length !== buffer.length) {
    throw new Error('PDF size changed while normalizing timestamps')
  }
  return result
}
