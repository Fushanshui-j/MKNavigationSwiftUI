# MKNavigationSwiftUI

通过 UIHostingController 为 SwiftUI 页面提供 UIKit 导航和页面配置。支持 iOS 16 及以上，使用 Swift 6.2 工具链。

## 运行完整示例

```bash
git clone https://github.com/Fushanshui-j/MKNavigationSwiftUI.git
open MKNavigationSwiftUI/Example/MKNavigationSwiftUIExample.xcodeproj
```

用支持 Swift 6.2 的 Xcode 打开[示例工程](Example/MKNavigationSwiftUIExample.xcodeproj)，选择 **MKNavigationSwiftUIExample** 和 iOS 16 或更高版本的 iPhone 模拟器，按 **⌘R**。工程直接引用仓库内的组件源码。首次解析第三方依赖时需要联网，真机运行还需选择签名团队。

[查看完整示例源码](Example/Example.swift) · 集成到已有 App 时，只需参考页面和调用逻辑，保留自己项目的 App 入口。

<img src="Docs/Example.jpg" width="280" alt="MKNavigationSwiftUI 示例在 iPhone 模拟器中的运行效果">

### 操作步骤与预期结果

示例展示同一张名片的两条进入路径。根视图 MKExample 通过 MKNavigationPreview 创建导航容器，MKHome 和 MKDetail 由不同宿主承载。

| 路径 | 操作 | 返回方式 |
| --- | --- | --- |
| 声明式链接 | 点「以访客身份查看」打开访客名片 | 侧滑、系统按钮或「返回编辑」 |
| 校验后跳转 | 输入昵称并点「查看我的名片」。空白昵称不能提交 | 这条路径关闭侧滑，点页面按钮或系统返回按钮 |

两次进入都调用详情页环境里的 `navigation.pop()` 返回。返回后首页保留原来的昵称。可反复进入验证没有重复压栈。将页面移入已有 UIKit 工程时，按下文的宿主方式接入即可，避免创建第二个导航栈。

## 集成

### Swift Package Manager

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKNavigationSwiftUI.git`，选择分支 `master`，将 `MKNavigationSwiftUI` 添加到 App Target。手写 Package.swift 时，分别加入以下两项。

```swift
// Package.dependencies
.package(url: "https://github.com/Fushanshui-j/MKNavigationSwiftUI.git", branch: "master")

// target.dependencies
.product(name: "MKNavigationSwiftUI", package: "MKNavigationSwiftUI")
```

### CocoaPods

```ruby
pod 'MKNavigation', :git => 'https://github.com/Fushanshui-j/MKNavigation.git', :branch => 'master'
pod 'MKKeyboard', :git => 'https://github.com/Fushanshui-j/MKKeyboard.git', :branch => 'master'
pod 'MKNavigationSwiftUI', :git => 'https://github.com/Fushanshui-j/MKNavigationSwiftUI.git', :branch => 'master'
```

执行 `pod install` 后打开工作区。两种方式任选其一。

## 接入已有 UIKit 导航栈

在 App Target 添加 MKNavigation 产品。在 SceneDelegate 中创建窗口后使用下列代码，两个 import 放在文件顶部。

```swift
import MKNavigation
import MKNavigationSwiftUI

let root = MKHostingController(rootView: MKHome())
window?.rootViewController = MKNavigationController(rootViewController: root)
```

已有 MKNavigationController 时，直接 push 一个 MKHostingController 即可。避免在每个详情页外再创建新的导航栈。

### 页面配置

| 参数 | 默认值 | 使用场景 |
| --- | --- | --- |
| navigationBarVisibility | .visible | 全屏页面可设为 .hidden |
| isSwipeBackEnabled | true | 未保存的编辑页可禁用侧滑 |
| isEnableIQKeyboard | false | 有输入内容的页面按需开启键盘避让 |
| isEnableIQAutoToolbar | false | 在键盘上方显示工具栏 |
| keyboardShouldResignOnTouchOutside | true | 点击输入区外收起键盘 |

单独预览 MKHome 或 MKDetail 缺少环境对象时，用 `MKNavigationPreview { MKHome() }` 包裹页面。示例详情只演示导航，若要观察键盘设置，可在详情页增加 TextField。

## 页面跳转时，谁负责什么

1. UIKit 的 `MKNavigationController` 持有导航栈。每个 SwiftUI 页面由一个 `MKHostingController` 承载。
2. 宿主向内容注入 `MKNavigation` 环境对象。`MKNavigationPushLink` 在点击时创建目的视图，使用传入的 `configuration` 创建下一页的宿主。
3. 详情使用自己的 `navigation.pop()` 返回。通过 `sheet` 打开的弹窗仍使用 SwiftUI 的 `dismiss` 关闭。

### 需要先校验再跳转

将下列视图放在示例文件中，用 `MKNavigationPreview { FormPage() }` 作为预览入口。先输入昵称再点击继续。确认页禁止侧滑，但仍可点“修改”返回。

```swift
import SwiftUI
import MKNavigationSwiftUI

struct FormPage: View {
    @EnvironmentObject private var navigation: MKNavigation
    @State private var name = ""

    var body: some View {
        VStack {
            TextField("昵称", text: $name)
            Button("继续") {
                navigation.push(ConfirmPage(name: name),
                                configuration: .init(isSwipeBackEnabled: false))
            }.disabled(name.isEmpty)
        }.padding()
    }
}

struct ConfirmPage: View {
    @EnvironmentObject private var navigation: MKNavigation
    let name: String

    var body: some View {
        VStack {
            Text(name)
            Button("修改") { navigation.pop() }
        }
    }
}
```

**点击没有反应时**，先确认宿主已进入窗口、属于导航栈、是栈顶且当前没有转场。任何一个条件不满足都会跳过操作。异步请求完成后如果原页面已退出，避免从旧页面继续发起跳转。

**运行时修改配置**，在持有宿主的 UIKit 代码中设置 `host.pageConfiguration.isSwipeBackEnabled = true`。稳定显示的栈顶页会立即同步。`host.updateContent(...)` 用于替换同类型内容，保留原导航对象。

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
