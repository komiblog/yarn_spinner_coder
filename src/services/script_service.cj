package yarnSpinnerCoder.services

import std.core.*
import std.fs.Path
import yarnSpinnerCoder.utils.*

public class ScriptService {
  // maxRetries: 生成-校验的重试次数（包含首次），默认 1 次
  public static func generateYarn(prompt: String, maxRetries: Int32): (String, String) {
    println("=== 开始生成 Yarn 剧本 ===")
    println("输入用户提示词: " + prompt)
    println("最大重试次数: " + maxRetries.toString())
    
    let mg = MermaidGenerator()
    let yc = YarnConverter()

    // 根据主题生成 Mermaid 流程图
    println("--- 步骤1: 生成 Mermaid 流程图 ---")
    let mermaid = mg.generate(prompt)
    println("生成的 Mermaid 流程图:")
    println(mermaid)
    println("--- Mermaid 生成完成 ---")

    var attempt: Int32 = 0
    var yarn: String = ""
    var lastReport: String = ""
    while (attempt < maxRetries) {
      attempt += 1
      println("--- 步骤2: 第 " + attempt.toString() + " 次尝试生成 Yarn 剧本 ---")
      
      yarn = yc.toYarn(mermaid)
      println("生成的 Yarn 剧本:")
      println(yarn)
      println("--- Yarn 剧本生成完成 ---")

      // 校验（写入临时文件，跑 yarnflow）
      println("--- 步骤3: 验证 Yarn 剧本语法 ---")
      let tmp = saveTempFile("temp", yarn).toString()
      println("临时文件路径: " + tmp)
      
      let (ok, report) = validateWithYarnflow(tmp)
      lastReport = report
      println("验证结果: " + (if (ok) { "通过" } else { "失败" }))
      println("验证报告:")
      println(report)
      
      // 清理临时文件
      try {
        removeIfExists(Path(tmp))
        println("临时文件已清理: " + tmp)
      } catch (e: Exception) {
        println("清理临时文件失败: " + e.toString())
      }
      
      if (ok) {
        println("=== Yarn 剧本生成成功 ===")
        return (yarn, "ok")
      } else {
        println("验证失败，准备重试...")
      }
    }
    println("=== 所有重试次数用完，生成失败 ===")
    return (yarn, "validate_failed:\n" + lastReport)
  }
}
