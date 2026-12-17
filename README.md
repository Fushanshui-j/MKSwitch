# MKSwitch

支持图片、颜色、拖动与触觉反馈的 UIKit 开关。支持 iOS 16+，使用 Swift 6.2 或更高版本的工具链。

## 运行示例

克隆仓库后，在 Xcode 打开 [MKSwitchExample.xcodeproj](Example/MKSwitchExample.xcodeproj)，选择 iPhone 模拟器或真机，按 ⌘R。示例直接引用本地 Package，可在 [示例源码](Example/MKSwitchExample.swift) 中查看完整实现。

UIKit 演示开关颜色、图片、渐变、尺寸和禁用状态。点击或拖动开关观察事件，也可对比两种代码切换方式。

<img src="Docs/MKSwitch1.jpg" width="275" alt="MKSwitch 示例">

## 案例演练 · 区分用户操作与代码回填

| 操作 | 界面变化 | 是否收到 valueChanged |
| --- | --- | --- |
| 点「消息通知」 | 滑块移动，底部显示开启或关闭 | 是 |
| 将滑块拖到另一端并松手 | 状态改变，底部更新提示 | 是 |
| 点「动画切换」 | 「消息通知」带动画切换 | 否 |
| 点「立即切换」 | 「消息通知」直接切换 | 否 |
| 点「不可操作」 | 保持禁用 | 否 |

**保存设置的做法**　进入页面时用 `setOn(_:animated:)` 回填服务端的值，在 `.valueChanged` 中提交用户的新选择。保存期间可以暂时禁用控件，失败时再用 `setOn` 恢复旧值。这样回滚不会重复请求接口。

「夜间阅读」适合查看滑块图片，「渐变背景」展示轨道图片。设置图片后若调整颜色没有视觉变化，先清除对应的图片。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKSwitch.git`，选择分支 `master`，将 `MKSwitch` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKSwitch.git", branch: "master")

// target.dependencies
.product(name: "MKSwitch", package: "MKSwitch")
```

### CocoaPods

```ruby
pod 'MKSwitch', :git => 'https://github.com/Fushanshui-j/MKSwitch.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## UIKit 用法

将下方控件创建代码放在控制器的 `viewDidLoad()` 中，导入语句放在文件顶部。

```swift
import UIKit
import MKSwitch

let toggle = MKSwitch(frame: .zero)
toggle.onTintColor = .systemTeal
toggle.tintColor = .systemGray4
toggle.thumbTintColor = .white
toggle.setOn(true, animated: false)
toggle.addAction(UIAction { [weak toggle] _ in
    print(toggle?.isOn == true ? "开启" : "关闭")
}, for: .valueChanged)

view.addSubview(toggle)
toggle.translatesAutoresizingMaskIntoConstraints = false
NSLayoutConstraint.activate([
    toggle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
    toggle.centerYAnchor.constraint(equalTo: view.centerYAnchor)
])
```

- 用户点击或拖动并改变状态时触发 `.valueChanged` 和 `feedback`。直接设置 `isOn` 或调用 `setOn(_:animated:)` 只更新状态与外观。
- 用 `onImage` 和 `offImage` 替换轨道背景颜色，`thumbImage` 替换滑块颜色。示例用渐变图片演示两种轨道状态。
- 支持固有尺寸和宽高约束。`isEnabled = false` 可禁止操作。
- 默认轻触反馈，设置 `toggle.feedback = {}` 可以关闭。若项目另行集成 MKHapticManager，可在此闭包中调用 `MKHapticManager.shared.triggerHaptic(.light)`。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
