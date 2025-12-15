//
//  ContentView.swift
//  kb2
//
//  Created by Bryant D. Thomas on 10/9/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var inputTracker = InputTracker()
    @State private var isTesting = false
    @GestureState private var isLongPressing = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Bluetooth Keyboard Debugger")
                .font(.title)
                .padding(.top)
            
            // Display area for received inputs
            ScrollViewReader { proxy in
                ScrollView {
                    Text(inputTracker.displayText)
                        .font(.system(.body, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .id("bottom")
                }
                .onChange(of: inputTracker.displayText) {
                    withAnimation {
                        proxy.scrollTo("bottom", anchor: .bottom)
                    }
                }
            }
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
            .padding(.horizontal)
            
            // Status indicator
            HStack {
                Circle()
                    .fill(isTesting ? Color.green : Color.red)
                    .frame(width: 12, height: 12)
                Text(isTesting ? "Testing Active" : "Testing Inactive")
            }
            .font(.caption)
            
            Spacer()
        }
        .background(KeyInputView(inputTracker: inputTracker).frame(width: 0, height: 0))
        .contentShape(Rectangle())
        .onTapGesture {
            inputTracker.clear()
        }
        .gesture(
            LongPressGesture(minimumDuration: 0.5)
                .updating($isLongPressing) { currentState, gestureState, transaction in
                    gestureState = currentState
                }
                .onEnded { _ in
                    self.startStopTest()
                }
        )
        .scaleEffect(isLongPressing ? 0.95 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.5), value: isLongPressing)
    }
    
    private func startStopTest() {
        if isTesting {
            inputTracker.stop()
        } else {
            inputTracker.start()
        }
        isTesting.toggle()
    }
}

// UIKit bridge for capturing keyboard events
private struct KeyInputView: UIViewRepresentable {
    @ObservedObject var inputTracker: InputTracker

    func makeUIView(context: Context) -> InputCaptureView {
        let view = InputCaptureView()
        view.inputTracker = inputTracker
        return view
    }

    func updateUIView(_ uiView: InputCaptureView, context: Context) {
        DispatchQueue.main.async {
            // It's important to become first responder to receive key events.
            if uiView.window != nil, !uiView.isFirstResponder {
                uiView.becomeFirstResponder()
            }
        }
    }

    // A custom UIView that can become first responder and handle key events.
    class InputCaptureView: UIView {
        weak var inputTracker: InputTracker?

        override var canBecomeFirstResponder: Bool {
            return true
        }
        
        override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
            inputTracker?.handlePresses(presses)
            super.pressesBegan(presses, with: event)
        }
        
        override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
            inputTracker?.handlePresses(presses)
            super.pressesEnded(presses, with: event)
        }
        
        override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
            inputTracker?.handlePresses(presses)
            super.pressesCancelled(presses, with: event)
        }
    }
}



struct KeyboardDebuggerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

#Preview {
    ContentView()
}
