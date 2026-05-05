//
//  RichTextHTMLConverter.swift
//  RichTextEditor
//
//  Created by Kitlabs Apps on 01/05/26.
//
import UIKit
import Foundation

class RichTextHTMLConverter {

    static func toHTML(_ attributed: NSAttributedString) -> String {
        return convertToQuillHTML(attributed)
    }

    static func cleanHTML(_ html: String) -> String {
        return convertClassesToInlineStyles(in: html)
    }
}

func convertToQuillHTML(_ attributedString: NSAttributedString) -> String {
    let fullRange = NSRange(location: 0, length: attributedString.length)
    var html = "<p>"

    attributedString.enumerateAttributes(in: fullRange, options: []) { attributes, range, _ in
        let substring = attributedString.attributedSubstring(from: range).string
            .replacingOccurrences(of: "\n", with: "<br>") // support line breaks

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

            // Include font family and size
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
            openTags = openTags.replacingOccurrences(of: ">", with: " style=\"\(styleString)\">", options: .literal, range: openTags.range(of: ">"))
        }

        html += "\(openTags)\(substring)\(closeTags)"
    }

    html += "</p>"
    return html
}


func rgbString(from color: UIColor) -> String {
    var red: CGFloat = 0
    var green: CGFloat = 0
    var blue: CGFloat = 0

    // Force resolve dynamic color (for trait environments)
    let resolvedColor = color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))

    if resolvedColor.getRed(&red, green: &green, blue: &blue, alpha: nil) {
        let r = Int(red * 255)
        let g = Int(green * 255)
        let b = Int(blue * 255)
        return "rgb(\(r), \(g), \(b))"
    } else {
        // Fallback to black if RGB extraction fails
        return "rgb(0, 0, 0)"
    }
}


func convertToQuillStyleHTML(_ html: String) -> String {
    var clean = html
    
    // Replace inline bold styling with <strong>
    clean = clean.replacingOccurrences(of: #"style="[^"]*font-weight:\s*bold;?[^"]*""#, with: "", options: .regularExpression)
    clean = clean.replacingOccurrences(of: "<span>", with: "<strong>")
    clean = clean.replacingOccurrences(of: "</span>", with: "</strong>")

    // Italics → <em>
    clean = clean.replacingOccurrences(of: #"style="[^"]*font-style:\s*italic;?[^"]*""#, with: "", options: .regularExpression)
    clean = clean.replacingOccurrences(of: "<span>", with: "<em>")
    clean = clean.replacingOccurrences(of: "</span>", with: "</em>")

    // Underline → <u>
    clean = clean.replacingOccurrences(of: #"style="[^"]*text-decoration:\s*underline;?[^"]*""#, with: "", options: .regularExpression)
    clean = clean.replacingOccurrences(of: "<span>", with: "<u>")
    clean = clean.replacingOccurrences(of: "</span>", with: "</u>")

    return clean
}



///To Converting HTML_to_QUIL
func convertClassesToInlineStyles(in html: String) -> String {
    
    // Extract CSS inside <style>...</style>
    guard let styleStart = html.range(of: "<style type=\"text/css\">"),
          let styleEnd = html.range(of: "</style>") else {
        return html
    }
    let cssBlock                                                    = html[styleStart.upperBound..<styleEnd.lowerBound]
    // Match CSS classes like `.s1 { color: red; font-size: 12px; }`
    let regex                                                       = try! NSRegularExpression(pattern: "\\.(\\w+)\\s*\\{([^\\}]*)\\}",
                                                                                               options: [])
    let cssMatches                                                  = regex.matches(in: String(cssBlock),
                                                                                    range: NSRange(location: 0, length: cssBlock.count))
    var classToStyle                                                : [String: String] = [:]
    for match in cssMatches {
        
        if let classRange = Range(match.range(at: 1), in: cssBlock), let styleRange = Range(match.range(at: 2), in: cssBlock) {
            
            let className                                           = String(cssBlock[classRange])
            let style                                               = String(cssBlock[styleRange]).trimmingCharacters(in:
                                                                        .whitespacesAndNewlines)
            classToStyle[className]                                 = style
        }
    }
    var output                                                      = html
    // Replace class="s1" with style="..."
    for (className, style) in classToStyle {
        
        let classPattern                                            = "class=\"\(className)\""
        output                                                      = output.replacingOccurrences(of: classPattern, with: "style=\"\(style)\"")
    }
    // Remove the <style> tag entirely
    if let styleStart = output.range(of: "<style type=\"text/css\">"), let styleEnd = output.range(of: "</style>") {
       
        output.removeSubrange(styleStart.lowerBound..<styleEnd.upperBound)
    }
    return output
}

