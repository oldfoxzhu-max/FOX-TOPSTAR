# 明日之星 · Windows 1.6.2

**已安装 1.4.0 或更高版本** 请先保存编辑内容。按 **F8** 打开「软件中心」，点「检查更新」，在「主播工作台」一行点 **立即更新**。程序会下载、校验、备份、替换并重启，原来的快捷方式继续使用。请在下播后更新。

**首次安装或没有「立即更新」按钮** 可直接[下载 Windows 64 位 EXE](https://github.com/oldfoxzhu-max/FOX-TOPSTAR/releases/download/v1.6.2/TOPSTAR_Desktop_1.6.2_Win64.exe)，或下载[备用 ZIP](https://github.com/oldfoxzhu-max/FOX-TOPSTAR/releases/download/v1.6.2/TOPSTAR_Desktop_1.6.2.zip) 后完整解压。1.2.0、1.3.0 和 1.3.1 用户可保存编辑内容，保持旧程序运行，下载新版 EXE 到其他位置并双击，看到原位更新提示后核对路径再确认。若无提示，请退出旧版，备份后将新版放到原位置并保留旧文件名。

### 工作台更新 · 两条新备用线路

**1.6.2 更换了两条免费备用线路。** 主线路不可用时，软件中心会从备用地址查找工作台新版，下载失败会换线路重试。公共加速服务可能因地区和网络而不可用。独立插件仍使用原有线路。

**旧版连不上 GitHub**　新线路在安装 1.6.2 后生效。旧版若提示下载失败，请从群文件下载 1.6.2，全部解压。下播并保存内容，保持旧版运行，双击解压出的程序，核对旧版路径后确认更新。如未提示，关闭旧版，单独启动新版并更新桌面快捷方式。点右上角昵称，在菜单底部核对版本号。

备用检查使用固定仓库的公开版本清单，可经 raw.githubusercontent.com 或 jsDelivr 读取。备用下载会尝试 fastgit.cc、github.ednovas.xyz 等公共服务及仓库分片。仅请求公开的版本和文件，服务商能看到网络请求及来源 IP。客户端核对文件大小、SHA-256 和程序版本后才执行更新。

### 保留两款直播互动玩法

点首页底部 **04 公会插件 → 直播互动**，在列表顶部选游戏。题库已内置，不用另下插件。首次打开请预留 60 MB 本机空间。

- **猜猜这是什么？** 176 道图片题、20 道视频题。从局部猜物品，按 H 逐步拉远，空格揭晓。
- **猜猜这是 AI 吗？** 400 张实拍、90 张生成图和 30 道视频判断题。可选三图找 AI、单图判断或视频判断。
- 每轮随机 10 题。主播手动记录弹幕投票，直播姬或 OBS 捕获游戏浏览器窗口。按 F 全屏，T 倒计时，M 切换音效。素材与 AI 内容说明见游戏内「玩法说明」。
- 更新后点右上角昵称，在菜单底部确认「桌面版 1.6.2」。
- 继续使用原电脑上的成长记录和配置。请使用同一 Windows 用户及原账号，保留 WebView2 数据。

需要联网及 Microsoft Edge WebView2 运行时。账号菜单里的「检查网页更新」只刷新站点内容。此版本未做代码签名，已做构建检查及模拟测试，尚未进行 Windows 真机升级验证。

[下载 SHA-256 校验文件](https://github.com/oldfoxzhu-max/FOX-TOPSTAR/releases/download/v1.6.2/SHA256SUMS.txt)

<details>
<summary>three.js 许可</summary>

The MIT License

Copyright © 2010-2023 three.js authors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.

</details>

<details>
<summary>Microsoft WebView2 · LICENSE / NOTICE</summary>

```text
Copyright (C) Microsoft Corporation. All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are
met:

   * Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
   * Redistributions in binary form must reproduce the above
copyright notice, this list of conditions and the following disclaimer
in the documentation and/or other materials provided with the
distribution.
   * The name of Microsoft Corporation, or the names of its contributors 
may not be used to endorse or promote products derived from this
software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
"AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
NOTICES AND INFORMATION
Do Not Translate or Localize

This software incorporates material from third parties. Microsoft makes certain
open source code available at https://3rdpartysource.microsoft.com, or you may
send a check or money order for US $5.00, including the product name, the open
source component name, and version number, to:

Source Code Compliance Team
Microsoft Corporation
One Microsoft Way
Redmond, WA 98052
USA

Notwithstanding any other terms, you may reverse engineer this software to the
extent required to debug changes to any libraries licensed under the GNU Lesser
General Public License.

----------------------------------------------------------------

Antlr3.Runtime 3.5.2-rc1 - BSD 3-Clause

[The "BSD license"]
Copyright (c) 2011 The ANTLR Project
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

 1. Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.
 2. Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in the
    documentation and/or other materials provided with the distribution.
 3. Neither the name of the copyright holder nor the names of its
    contributors may be used to endorse or promote products derived from
    this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

---------------------------------------------------------

---------------------------------------------------------

StringTemplate4 4.0.9-rc1 - BSD 3-Clause

[The "BSD license"]
Copyright (c) 2011 The ANTLR Project
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions
are met:

 1. Redistributions of source code must retain the above copyright
    notice, this list of conditions and the following disclaimer.
 2. Redistributions in binary form must reproduce the above copyright
    notice, this list of conditions and the following disclaimer in the
    documentation and/or other materials provided with the distribution.
 3. Neither the name of the copyright holder nor the names of its
    contributors may be used to endorse or promote products derived from
    this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE AUTHOR ``AS IS'' AND ANY EXPRESS OR
IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES
OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED.
IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR ANY DIRECT, INDIRECT,
INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT
NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

---------------------------------------------------------

```

</details>
