//
//  TextFieldComponent.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct TextFieldComponent: View {
    
    let field: FormField
    @ObservedObject var viewModel: FormViewModel
    @Environment(\.appTheme) var theme
    
    @FocusState private var isFocused: Bool
    
    private var textBinding: Binding<String> {
        Binding(get: {viewModel.textValues[field.id] ?? ""}, set: { newValue in
            
            if let max = field.maxLength{
                viewModel.textValues[field.id] = String(newValue.prefix(max))
            }
            else {
                viewModel.textValues[field.id] = newValue
            }
            viewModel.clearError(for: field.id)
        })
    }
    
    private var errorMessage: String? {
        viewModel.errors[field.id]
    }
    
    private var currentCount: Int {
        viewModel.textValues[field.id]?.count ?? 0
    }
    
    private var borderColor: Color {
        if errorMessage != nil {
            return theme.error
        }
        if isFocused {
            return theme.border
        }
        return theme.border.opacity(0.5)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            
            HStack {
                
                Text(field.label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundStyle(theme.text)
                
                if field.required == true {
                    Text("*")
                        .font(.subheadline)
                        .foregroundStyle(theme.error)
                }
                
                Spacer()
                
                if let maxLength = field.maxLength {
                    Text(viewModel.characterCount(for: field.id, max: maxLength))
                        .font(.caption)
                        .foregroundStyle(currentCount >= maxLength ? theme.error : theme.text.opacity(0.5))
                }
                
            }
            
            inputField
                .padding(12)
                .background(theme.background)
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(theme.border, lineWidth: isFocused ? 2 : 1))
                
            if let error = errorMessage {
                HStack(spacing:4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundStyle(theme.error)
            }
        }
        .padding(.horizontal,16)
        .padding(.vertical,8)
    }
    
    @ViewBuilder
    private var inputField: some View {
        switch field.subtype {
            
        case .plain, .none:
            TextField(field.placeholder ?? "", text: textBinding)
                .focused($isFocused)
                .foregroundStyle(theme.text)
                .autocorrectionDisabled()
            
        case .multiline:
            TextField(field.placeholder ?? "",text: textBinding,axis: .vertical)
                .focused($isFocused)
                .foregroundStyle(theme.text)
                .lineLimit(3...6)
            
        case .number:
            TextField(field.placeholder ?? "0",text: textBinding)
                .focused($isFocused)
                .foregroundStyle(theme.text)
                .keyboardType(.decimalPad)
            
        case .uri:
            TextField(field.placeholder ?? "https://",text: textBinding)
                .focused($isFocused)
                .foregroundStyle(theme.text)
                .keyboardType(.URL)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            
        case .secure:
            SecureField(field.placeholder ?? "",
            text: textBinding)
            .focused($isFocused)
            .foregroundStyle(theme.text)
            
        case .unknown:
            TextField(field.placeholder ?? "",text: textBinding)
                .focused($isFocused)
                .foregroundStyle(theme.text)
        }
    }
}
