//
//  DismissKeyboardOnTap.swift
//  MiniChatApp
//
//  Created by Bobur Sobirjanov on 12/28/26.
//

import SwiftUI

struct DismissKeyboardOnTap: ViewModifier {
    let action: () -> Void
    func body(content: Content) -> some View {
        content
            .onTapGesture {
                action()
            }
    }
}

extension View {
    func dismissKeyboardOnTap(action: @escaping () -> Void) -> some View {
            self
            .modifier(DismissKeyboardOnTap(action: action))
    }
}
