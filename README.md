# MKSwitch

支持图片、颜色、拖动与触觉反馈的 UIKit 开关。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

用 Xcode 打开 [示例工程](Example/MKSwitchExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。工程通过相对路径引用本地包。[查看完整示例](Example/MKSwitchExample.swift)。

点击或拖动开关，控制台会打印新状态。程序赋值用 setOn(_:animated:)。默认触觉为轻触，可将 feedback 设为空闭包来关闭，或注入 MKHapticManager 的回调。

## Swift Package Manager

本地开发时在 Xcode 中选择 File → Add Package Dependencies → Add Local，选择本仓库根目录并勾选 `MKSwitch`。使用远程版本时，添加以下依赖，并在目标的 dependencies 中添加 `.product(name: "MKSwitch", package: "MKSwitch")`。

```swift
.package(url: "https://github.com/Fushanshui-j/MKSwitch.git", from: "1.0.0")
```

## CocoaPods

在 Podfile 的应用 target 内添加以下一行，按实际目录调整路径，再运行 `pod install` 并打开生成的 workspace。

```ruby
pod 'MKSwitch', :path => '../MKSwitch'
# 使用远程版本时，可将上面一行替换成下面一行
# pod 'MKSwitch', :git => 'https://github.com/Fushanshui-j/MKSwitch.git', :tag => '1.0.0'
```

依赖情况：仅使用系统框架。

## 使用片段

```swift
import MKSwitch

let toggle = MKSwitch(frame: .zero)
toggle.onTintColor = .systemTeal
toggle.setOn(true, animated: false)
toggle.addAction(UIAction { [weak toggle] _ in
    print(toggle?.isOn == true ? "已开启" : "已关闭")
}, for: .valueChanged)
```

## 作者

[Fushanshui](https://github.com/Fushanshui-j)

## 许可

见 [LICENSE](LICENSE)。
