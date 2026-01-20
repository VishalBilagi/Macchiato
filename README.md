# Macchiato

![Macchiato Banner](Media/banner.jpg)

**Macchiato** is a lightweight, productivity-focused macOS menubar application designed for quick task tracking without the clutter of a full window.

## Key Features

*   **Menubar Native**: Lives entirely in your menubar with a custom icon, keeping your workspace clean.
*   **Zero-Clock Interaction**: Features a native **click-hold-drag-release** gesture. Just click the icon, drag down to a task, and release to instantly mark it as complete.
*   **Rapid Entry**: Features an **inline text input** directly at the top of the menu. Just start typing and press Enter to add a new task.
*   **Smart Persistence**: Powered by **SwiftData** for seamless background saving. Your tasks are always there, even after a reboot.
*   **Focused Workflow**: Limits you to **10 active tasks** at a time to encourage focus and completion rather than endless list-making.
*   **Automated Archiving**: Completed tasks stay visible for 1.5 seconds for visual feedback before automatically moving to an expandable **Archive** submenu.
*   **Intelligent UI**: Truncated long task titles show their full content via **hover tooltips**.

## Installation

1. Clone the repository.
2. Open `Macchiato.xcodeproj` in Xcode.
3. Build and Run (**⌘R**).

## Tech Stack

- **Language**: Swift
- **Framework**: AppKit + SwiftUI
- **Persistence**: SwiftData
- **Platform**: macOS 14.0+
