# MKNavigationSwiftUI

通过 UIHostingController 为 SwiftUI 页面提供 UIKit 导航和页面配置。支持 iOS 16 及以上，使用 Swift 6.2 工具链。

## 远端接入

在 Xcode 的 Add Package Dependencies 中输入 `https://github.com/Fushanshui-j/MKNavigationSwiftUI.git`，选择 Branch 并填写 `master`，把 `MKNavigationSwiftUI` 产品添加到应用 target。

使用 CocoaPods 时，将以下声明放进 Podfile 的应用 target，执行 `pod install` 后打开工作区。多个组件共用的依赖只声明一次。

```ruby
pod 'MKNavigation', :git => 'https://github.com/Fushanshui-j/MKNavigation.git', :branch => 'master'
pod 'MKKeyboard', :git => 'https://github.com/Fushanshui-j/MKKeyboard.git', :branch => 'master'
pod 'MKNavigationSwiftUI', :git => 'https://github.com/Fushanshui-j/MKNavigationSwiftUI.git', :branch => 'master'
```

## 本地接入

Swift Package Manager 在 Xcode 选择 Add Package Dependencies → Add Local，选择本目录，将 MKNavigationSwiftUI 添加到应用目标。

CocoaPods 在应用 target 中加入以下内容，按实际目录调整路径并执行 `pod install`。

```ruby
pod 'MKNavigation', :path => '../MKNavigation'
pod 'MKKeyboard', :path => '../MKKeyboard'
pod 'MKNavigationSwiftUI', :path => '../MKNavigationSwiftUI'
```

### 多个本地包一起开发

单独添加本包时，SwiftPM 默认从 GitHub 的 `master` 读取 MKNavigation 和 MKKeyboard。若应用也直接添加了这两个包的本地目录，需要让本包使用相同路径，否则会出现 `Conflicting identity`。

将以下目录放在同一层。只需保留实际使用的上层包。

```text
Components/
├── MKNavigation/
├── MKKeyboard/
├── MKBaseUI/
└── MKNavigationSwiftUI/
```

在 `Components` 中运行以下命令，然后在 Xcode 重新解析包依赖。标记文件只在本机生效，已加入 Git 忽略列表。

```sh
for package in MKBaseUI MKNavigationSwiftUI; do
    if [ -d "$package" ]; then
        touch "$package/.use-local-packages"
        touch "$package/Package.swift"
    fi
done
```

在包目录运行 `swift package dump-package`，确认两项依赖均显示 `fileSystem`，路径指向上面的同级目录。若标记存在但缺少目录，请补齐源码。恢复远端时删除两个上层包各自的标记文件，更新 Package.swift 的修改时间，移除应用中相应的本地覆盖并重新解析。此开关只影响 SwiftPM 的这两个依赖。

## 运行案例 · 从首页打开详情再返回

把 [MKExample.swift](Example/MKExample.swift) 加入 SwiftUI App 的应用目标。文件中已定义 MKHome、MKDetail 和 MKExample，下面任选一种入口。

### 方式一 · SwiftUI 预览或测试页面

将现有 ContentView 的 body 改为 `MKExample()`，也可以在示例文件结尾添加以下预览。

```swift
#Preview {
    MKExample()
}
```

1. 进入交互预览，点击「打开详情」。页面由 MKNavigationPushLink 压入导航栈。
2. 点击详情页中的「返回」。MKDetail 从环境中取得 MKNavigation，调用 pop 回到首页。
3. 再次进入详情，尝试系统侧滑返回。把链接的配置改为 `.init(isSwipeBackEnabled: false)` 后再次测试，此时页面按钮仍能返回。

### 方式二 · 已有 UIKit 导航栈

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

## 示例源码与扩展点

把 MKHostingController(rootView: MKHome()) 作为 MKNavigationController 的根控制器。MKNavigationPushLink 创建新页面并注入 MKNavigation，详情页通过环境对象 pop。用 MKPageConfiguration 控制导航栏、侧滑和键盘。预览可传入 makeNavigation 工厂及 backgroundColor。

SwiftPM 会根据本地联调标记选择 MKNavigation 和 MKKeyboard 的来源，无需 MKBaseUI。

[示例源码](Example/MKExample.swift)

```swift
import SwiftUI
import MKNavigationSwiftUI

struct MKHome: View {
    var body: some View {
        MKNavigationPushLink(configuration: .init(isEnableIQKeyboard: true)) {
            MKDetail()
        } label: {
            Text("打开详情")
        }
    }
}

struct MKDetail: View {
    @EnvironmentObject private var navigation: MKNavigation
    var body: some View {
        Button("返回") { navigation.pop() }
    }
}

struct MKExample: View {
    var body: some View {
        MKNavigationPreview { MKHome() }
    }
}
```

## 作者与许可

[Fushanshui](https://github.com/Fushanshui-j) · [LICENSE](LICENSE)
