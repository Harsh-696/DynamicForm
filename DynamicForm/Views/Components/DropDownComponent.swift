//
//  DropDownComponent.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import SwiftUI

struct DropDownComponent: View {
    let field: FormField
    @ObservedObject var viewModel: FormViewModel
    @Environment(\.appTheme) var theme
    
    @State private var isExpanded: Bool = false
    
    private var selectedIds: Set<String> {
        viewModel.dropdownValues[field.id] ?? []
    }
    
    private var errorMessage: String? {
        viewModel.errors[field.id]
    }
    
    private var options: [DropdownOption] {
        field.options ?? []
    }
    
    private var selectionLabel: String {
        if selectedIds.isEmpty {
            return "Select \(field.label)"
        }
        
        let selectedLabels = options.filter { selectedIds.contains($0.id) }
            .map {$0.label}
        
        return selectedLabels.joined(separator: ", ")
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
                        .foregroundStyle(theme.error)
                        .font(.subheadline)
                }
                
            }
            
            Button {
                
                guard !options.isEmpty else {
                    return
                }
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
                
            } label: {
                HStack {
                    Text(selectionLabel)
                        .font(.body)
                        .foregroundStyle(selectedIds.isEmpty ? theme.text.opacity(0.4) : theme.text)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    
                    Spacer()
                    
                    if options.isEmpty {
                        Image(systemName: "slash.circle")
                            .font(.caption)
                            .foregroundColor(theme.text.opacity(0.4))
                        
                        Text("No options available")
                            .font(.caption)
                            .foregroundStyle(theme.text.opacity(0.4))
                    }
                    
                    Image(systemName: "chevron.down")
                        .font(.caption)
                        .foregroundStyle(theme.text.opacity(0.5))
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    
                }
                .padding(12)
                .background(theme.background)
                .cornerRadius(8)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(errorMessage != nil ? theme.error : theme.border.opacity(isExpanded ? 1 : 0.5), lineWidth: isExpanded ? 2 : 1))
            }
            .disabled(options.isEmpty)
            
            if isExpanded && !options.isEmpty {
                VStack(spacing: 0) {
                    ForEach(options) { option in
                        optionRow(option: option)
                        
                        if option.id != options.last?.id {
                            Divider()
                                .background(theme.border.opacity(0.3))
                        }
                    }
                }
                .background(theme.background)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(theme.border.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.08), radius: 8, y: 4)
                .transition(.opacity.combined(with: .scale(scale: 0.97, anchor: .top)))
            }
            
            if let error = errorMessage {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.caption)
                    Text(error)
                        .font(.caption)
                }
                .foregroundStyle(theme.error)
            }
            
            if field.allowMultiple == true && !selectedIds.isEmpty {
                Text("\(selectedIds.count) selected")
                    .font(.caption)
                    .foregroundStyle(theme.border)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    
    @ViewBuilder
    private func optionRow(option: DropdownOption) -> some View {
        Button {
            handleSelection(option: option)
            viewModel.clearError(for: field.id)
        } label: {
            HStack {
                if field.allowMultiple == true {
                    Image(systemName: selectedIds.contains(option.id)
                          ? "checkmark.square.fill"
                          : "square"
                    )
                    .foregroundColor(
                        selectedIds.contains(option.id)
                        ? theme.border
                        : theme.text.opacity(0.4)
                    )
                } else {
                    Image(systemName: selectedIds.contains(option.id)
                          ? "checkmark.circle.fill"
                          : "circle"
                    )
                    .foregroundColor(
                        selectedIds.contains(option.id)
                        ? theme.border
                        : theme.text.opacity(0.4)
                    )
                }
                
                Text(option.label)
                    .font(.body)
                    .foregroundStyle(theme.text)
                
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    private func handleSelection(option: DropdownOption) {
        if field.allowMultiple == true {
            if viewModel.dropdownValues[field.id] == nil {
                viewModel.dropdownValues[field.id] = []
            }
            
            if viewModel.dropdownValues[field.id]!.contains(option.id) {
                viewModel.dropdownValues[field.id]!.remove(option.id)
            } else {
                viewModel.dropdownValues[field.id]!.insert(option.id)
            }
        } else {
            viewModel.dropdownValues[field.id] = [option.id]
            
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded = false
            }
        }
    }
}
