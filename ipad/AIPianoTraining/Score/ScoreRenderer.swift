import Foundation

/// 生成包含 MusicXML 内容的 OSMD 渲染页面 HTML。
/// WebView 加载时以 Resources/Web/ 为 baseURL，可解析 opensheetmusicdisplay.min.js。
enum ScoreRenderer {

    static func html(musicXML: String, darkMode: Bool = false) -> String {
        let escaped = musicXML
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "`",  with: "\\`")

        let bg   = darkMode ? "#1c1c1e" : "#ffffff"
        let fg   = darkMode ? "#f2f2f7" : "#000000"

        return """
        <!DOCTYPE html>
        <html>
        <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1, user-scalable=yes">
          <style>
            * { box-sizing: border-box; margin: 0; padding: 0; }
            html, body { background: \(bg); color: \(fg); width: 100%; }
            #osmd-container { padding: 16px; }
            #error-msg { color: #ff3b30; font-family: -apple-system; padding: 24px; }
          </style>
        </head>
        <body>
          <div id="osmd-container"></div>
          <div id="error-msg"></div>
          <script src="opensheetmusicdisplay.min.js"></script>
          <script>
            (function () {
              const xml = `\(escaped)`;
              const osmd = new opensheetmusicdisplay.OpenSheetMusicDisplay(
                "osmd-container",
                {
                  autoResize: true,
                  drawTitle: true,
                  drawComposer: true,
                  drawCredits: true,
                  followCursor: false,
                }
              );
              osmd.load(xml)
                .then(function () { osmd.render(); })
                .catch(function (err) {
                  document.getElementById("error-msg").textContent = "乐谱渲染失败：" + err.message;
                });
            })();
          </script>
        </body>
        </html>
        """
    }

    /// 从 app bundle 的 Resources/Web/ 目录获取 baseURL，供 WKWebView 解析本地 JS 文件。
    static var webBaseURL: URL? {
        Bundle.main.url(forResource: "opensheetmusicdisplay.min", withExtension: "js")?.deletingLastPathComponent()
    }
}
