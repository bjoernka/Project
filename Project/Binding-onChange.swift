//
//  Binding-onChange.swift
//  Project
//
//  Created by Bjoern Kaczmarek on 4/11/2022.
//

import SwiftUI

extension Binding {
    // method to execute function (update UI) whenever a value in EditItemView gets changed
    func onChange(_ handler: @escaping () -> Void) -> Binding<Value> {
        Binding(
            get: { self.wrappedValue },
            set: { newValue in
                self.wrappedValue = newValue
                handler()
            }
        )
    }
}
