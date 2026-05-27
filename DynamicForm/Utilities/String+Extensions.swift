//
//  String+Extensions.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import Foundation

extension String {
    
    var isValidHex: Bool {
        let hex = self.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        return hex.count == 6 && hex.allSatisfy({ $0.isHexDigit })
    }
    
    func truncated(to maxLength: Int) -> String {
        guard self.count > maxLength else { return self }
        return String(self.prefix(maxLength))
    }
    
    var isValidURL: Bool {
        guard let url = URL(string: self) else { return false }
        return url.scheme == "http" || url.scheme == "https"
    }

    var isBlank: Bool {
        return self.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
