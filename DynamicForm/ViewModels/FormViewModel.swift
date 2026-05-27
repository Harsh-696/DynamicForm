//
//  FormViewModel.swift
//  DynamicForm
//
//  Created by Harsh Singh on 25/05/26.
//

import Foundation
import Combine

enum LoadingState {
    case idle
    case loading
    case success
    case failure(String)
}

@MainActor
class FormViewModel: ObservableObject {
    
    @Published var payload: FormPayload?
    @Published var theme: AppTheme?
    @Published var sortedFields: [FormField] = []
    @Published var showSuccessAlert: Bool = false
    @Published var showValidationErrors: Bool = false
    
    @Published var textValues: [String:String] = [:]
    @Published var toggleValues: [String:Bool] = [:]
    @Published var dropdownValues: [String:Set<String>] = [:]
    @Published var checkboxValues: [String:Bool] = [:]
    @Published var errors: [String:String] = [:]
    @Published var loadingState: LoadingState = .idle
    
    init() {
        loadForm()
    }
    
    func loadForm() {
        loadingState = .loading
        guard let url = Bundle.main.url(forResource: "form_payload", withExtension: "json") else {
            loadingState = .failure("File not found in the bundle")
            print("File not found in the bundle")
            return
        }
        
        guard let data = try? Data(contentsOf: url) else {
            loadingState = .failure("Data could not be read from the file")
            print("Data could not be read from the file")
            return
        }
        
        guard let parsed = try? JSONDecoder().decode(FormPayload.self, from: data) else {
            loadingState = .failure("Could not parse the data")
            print("Could not parse the data")
            return
        }
        
        self.payload = parsed
        self.theme = AppTheme(from: parsed.theme)
        
        self.sortedFields = parsed.fields.filter{ $0.type != .unknown }.sorted { $0.order < $1.order }
        
        initDefaultValues()
        loadingState = .success
    }
    
    private func initDefaultValues() {
        
        for field in sortedFields {
            
            switch field.type {
                
                case .text:
                    var value = field.defaultValue ?? ""
                    
                    if let maxLength = field.maxLength, value.count > maxLength {
                        value = value.truncated(to: maxLength)
                    }
                    
                    textValues[field.id] = value
                    
                case .toggle:
                    toggleValues[field.id] = field.defaultValue == "true"
                    
                case .dropdown:
                    let defaults = field.defaultValues ?? []
                    dropdownValues[field.id] = Set(defaults)
                    
                case .checkbox:
                    checkboxValues[field.id] = false
                    
                case .unknown:
                    break
                
            }
        }
    }
    
    func validateAndSave() {
        
        errors = [:]
        var isValid = true
        showValidationErrors = true
        
        for field in sortedFields {
            
            guard field.required == true else {
                continue
            }
            
            switch field.type {
                
                case .text:
                    let value = textValues[field.id] ?? ""
                    
                    if value.isBlank {
                        errors[field.id] = field.errorMessage ?? "\(field.label) is required."
                        isValid = false
                        continue
                    }
                    
                    if field.subtype == .uri && !value.isValidURL {
                        errors[field.id] = "Please enter a valid URL."
                        isValid = false
                    }
                    
                case .dropdown:
//                    let options = field.options ?? []
                    let selected = dropdownValues[field.id] ?? []
//                    if options.isEmpty {
//                        continue
//                    }
                    if selected.isEmpty {
                        errors[field.id] = field.errorMessage ?? "Please select at least one option."
                        isValid = false
                    }
                    
                case .checkbox:
                    let isChecked = checkboxValues[field.id] ?? false
                    if !isChecked {
                        errors[field.id] = field.errorMessage ?? "This field is required."
                        isValid = false
                    }
                
                case .toggle:
                    break
                
                case .unknown:
                    break
                
            }
            
        }
        
        if isValid {
            printFormValues()
            showSuccessAlert = true
        }
        else {
            print("Validation failed \(errors.count) error(s) found")
        }
        
    }
    
    private func printFormValues() {
        
        var result: [String:Any] = [:]
        
        for field in sortedFields {
            
            switch field.type {
                
                case .text:
                    result[field.id] = textValues[field.id] ?? ""
                    
                case .toggle:
                    result[field.id] = toggleValues[field.id] ?? false
                    
                case .dropdown:
                    result[field.id] = Array(dropdownValues[field.id] ?? [])
                    
                case .checkbox:
                    result[field.id] = checkboxValues[field.id] ?? false
                
                case .unknown:
                    break
                    
            }
            
        }
        
        print("Form Submitted Successfully")
        print(result)
        
    }
    
    func clearError(for fieldId: String) {
        guard showValidationErrors else {
            return
        }
        errors.removeValue(forKey: fieldId)
    }
    
    func characterCount(for fieldId: String, max: Int) -> String {
        let current = textValues[fieldId]?.count ?? 0
        return "\(current)/\(max)"
    }
}
