//
//  FormField.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import Foundation

enum FieldType: String, Codable {
    
    case text = "TEXT"
    case dropdown = "DROPDOWN"
    case toggle = "TOGGLE"
    case checkbox = "CHECKBOX"
    case unknown

    
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let stringValue = try container.decode(String.self)
        self = FieldType(rawValue: stringValue) ?? .unknown
    }
}

enum TextSubType: String, Codable {
    case plain = "PLAIN"
    case multiline = "MULTILINE"
    case number = "NUMBER"
    case uri = "URI"
    case secure = "SECURE"
    case unknown
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let stringValue = try container.decode(String.self)
        self = TextSubType(rawValue: stringValue) ?? .unknown
    }
}

struct DropdownOption: Codable, Identifiable, Hashable {
    let id: String
    let label: String
}

struct FormField: Codable, Identifiable {
    
    let id: String
    let order: Int
    let type: FieldType
    let label: String
    
    let subtype: TextSubType?
    let placeholder: String?
    let maxLength: Int?
    let defaultValue: String?
    
    let options: [DropdownOption]?
    let allowMultiple: Bool?
    let defaultValues: [String]?
    
    let metadata: [String: String]?
    let clickableTextColor: String?
    
    let required: Bool?
    let errorMessage: String?
    
    enum CodingKeys: String, CodingKey {
        case id, order, label, subtype
        case placeholder, options, metadata, required
        case type = "type"
        case maxLength = "max_length"
        case defaultValue = "default_value"
        case defaultValues = "default_values"
        case allowMultiple = "allow_multiple"
        case clickableTextColor = "clickable_text_color"
        case errorMessage = "error_message"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id    = try container.decode(String.self, forKey: .id)
        order = try container.decode(Int.self, forKey: .order)
        label = try container.decode(String.self, forKey: .label)
        type  = try container.decode(FieldType.self, forKey: .type)
        
        subtype             = try container.decodeIfPresent(TextSubType.self,       forKey: .subtype)
        placeholder         = try container.decodeIfPresent(String.self,            forKey: .placeholder)
        maxLength           = try container.decodeIfPresent(Int.self,               forKey: .maxLength)
        options             = try container.decodeIfPresent([DropdownOption].self,  forKey: .options)
        allowMultiple       = try container.decodeIfPresent(Bool.self,              forKey: .allowMultiple)
        defaultValues       = try container.decodeIfPresent([String].self,          forKey: .defaultValues)
        metadata            = try container.decodeIfPresent([String: String].self,  forKey: .metadata)
        clickableTextColor  = try container.decodeIfPresent(String.self,            forKey: .clickableTextColor)
        required            = try container.decodeIfPresent(Bool.self,              forKey: .required)
        errorMessage        = try container.decodeIfPresent(String.self,            forKey: .errorMessage)
        
        if let stringValue = try? container.decodeIfPresent(String.self, forKey: .defaultValue) {
            defaultValue = stringValue
            
        } else if let boolValue = try? container.decodeIfPresent(Bool.self, forKey: .defaultValue) {
            defaultValue = boolValue ? "true" : "false"
        } else if let intValue = try? container.decodeIfPresent(Int.self, forKey: .defaultValue) {
            defaultValue = String(intValue)
        } else if let doubleValue = try? container.decodeIfPresent(Double.self, forKey: .defaultValue) {
            defaultValue = String(doubleValue)
        } else {
            defaultValue = nil
        }
    }
}
