# ✍️ iOS Rich Text → HTML Converter (Swift)

Convert `NSAttributedString` into clean HTML and Quill-compatible format for backend usage.

Designed for apps that require rich text editing and structured data export.

---

## 🚀 Features

* Convert `NSAttributedString` to HTML
* Supports **bold**, *italic*, underline
* Preserves font family and size
* Handles text color & background color
* Generates Quill-compatible HTML (`<strong>`, `<em>`)
* Lightweight and reusable

---

## 🧠 Why This Matters

iOS stores rich text as:

```swift id="asx912"
NSAttributedString
```

But most backends require:

* HTML
* structured content

👉 This utility bridges that gap.

---

## 🧩 Core Implementation

```swift id="d2j91x"
func convertToQuillHTML(_ attributedString: NSAttributedString) -> String {
    let fullRange = NSRange(location: 0, length: attributedString.length)
    var html = "<p>"

    attributedString.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
        
        let substring = attributedString.attributedSubstring(from: range).string
            .replacingOccurrences(of: "\n", with: "<br>")

        var openTags = ""
        var closeTags = ""
        var styleString = ""

        if let font = attributes[.font] as? UIFont {
            let traits = font.fontDescriptor.symbolicTraits

            if traits.contains(.traitBold) {
                openTags += "<strong>"
                closeTags = "</strong>" + closeTags
            }

            if traits.contains(.traitItalic) {
                openTags += "<em>"
                closeTags = "</em>" + closeTags
            }

            let fontFamily = font.familyName
            let fontSize = Int(font.pointSize)
            styleString += " font-family: '\(fontFamily)'; font-size: \(fontSize)px;"
        }

        if let underline = attributes[.underlineStyle] as? Int, underline != 0 {
            openTags += "<u>"
            closeTags = "</u>" + closeTags
        }

        if let textColor = attributes[.foregroundColor] as? UIColor {
            styleString += "color: \(rgbString(from: textColor));"
        }

        if let bgColor = attributes[.backgroundColor] as? UIColor {
            styleString += "background-color: \(rgbString(from: bgColor));"
        }

        if !styleString.isEmpty {
            openTags = openTags.replacingOccurrences(of: ">", with: " style=\"\(styleString)\">")
        }

        html += "\(openTags)\(substring)\(closeTags)"
    }

    html += "</p>"
    return html
}
```

---

## 🎨 Color Conversion

```swift id="x1p92m"
func rgbString(from color: UIColor) -> String {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0

    let resolvedColor = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))

    if resolvedColor.getRed(&red, green: &green, blue: &blue, alpha: nil) {
        return "rgb(\(Int(red*255)), \(Int(green*255)), \(Int(blue*255)))"
    }
    return "rgb(0, 0, 0)"
}
```

---

## 📦 Example Output

```html id="v2msl9"
<p>
  <strong style="color: rgb(255, 0, 0);">Hello</strong>
  <em>World</em>
</p>
```

---

## ⚡ Quill-Compatible Output

Uses:

* `<strong>` for bold
* `<em>` for italic
* inline styles for colors

👉 Compatible with editors like Quill.js

---

## ⚙️ Usage

```swift id="ux82bd"
let html = convertToQuillHTML(attributedText)
```

---

## 💡 Use Cases

* Chat apps
* Notes apps
* CMS editors
* Backend data storage
* Rich text syncing

---

## 🔗 Medium Article

Read full explanation here:
👉 https://medium.com/@manpreet.s_92558/handling-rich-text-data-in-ios-convert-nsattributedstring-to-html-quill-format-4dc640e0e4d1

---

## ✍️ Author

Built with 💙 by Manpreet Singh

