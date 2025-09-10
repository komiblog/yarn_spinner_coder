package yarnSpinnerCoder.utils
import std.regex.*
import std.process.*

public func extractMermaidCode(text: String): String {
  let pattern = Regex('(?<=<mermaid>)[\\s\\S]*?(?=<\\/mermaid>)')
  match (pattern.find(text)) {
    case Some(data) => return data.matchString(0)
    case None => throw Exception("提取Mermaid代码失败")
  }
}

public func extractYarnScript(text: String): String {
  let pattern = Regex('(?<=<yarn_script>)[\\s\\S]*?(?=<\\/yarn_script>)')
  match (pattern.find(text)) {
    case Some(data) => return data.matchString(0)
    case None => throw Exception("提取Yarn剧本失败")
  }
}

public func validateWithYarnflow(yarnFilePath: String): (Bool, String) {
  let yarnflowPath = "./resources/yarnflow"  // 可执行文件放 resources/
  let (code, stdoutB, stderrB) = executeWithOutput(yarnflowPath, [yarnFilePath])
  let out = String.fromUtf8(stdoutB) + String.fromUtf8(stderrB)
  if (code != 0) { return (false, out) }
  return (true, out)
}
