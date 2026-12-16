//  MKSwitchExample.swift
//  Created by Fushanshui

import SwiftUI
import UIKit
import MKSwitch

@main
struct MKSwitchExample: App {
    var body: some Scene {
        WindowGroup { MKDemoView() }
    }
}

struct MKDemoView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("MKSwitch").font(.headline)
            MKControl().fixedSize()
        }
    }
}

struct MKControl: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        let toggle = MKSwitch(frame: .zero)
        toggle.onTintColor = .systemTeal
        toggle.setOn(true, animated: false)
        toggle.addAction(UIAction { [weak toggle] _ in
            print(toggle?.isOn == true ? "已开启" : "已关闭")
        }, for: .valueChanged)
        return toggle
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}
