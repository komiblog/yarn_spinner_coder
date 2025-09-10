package yarnSpinnerCoder

import cjoy.*
import cjoy.macros.*
import cjoy.json.*
import std.core.*
import std.time.*
import yarnSpinnerCoder.services.*

@Json public struct GenerateRequest {
  var prompt: String = ""
  var retries: Int32 = 3   // 可选：重试次数（>=3）
}

@Json public struct GenerateResponse {
  var success: Bool = true
  var yarn: String = ""
  var message: String = ""
}

@Json public struct HealthResponse {
  var status: String = "ok"
  var ts: Int64 = 0
}

@Get[path = "/api/health", produce = "json"]
public func health(): HealthResponse {
  HealthResponse(status: "ok", ts: DateTime.now().toUnixTimeStamp().toSeconds())
}

@Post[path = "/api/generate", produce = "json"]
public func generate(@BodyParam req: GenerateRequest): (UInt16, GenerateResponse) {
  try {
    println("=== API 请求开始 ===")
    println("请求参数 - prompt: " + req.prompt)
    println("请求参数 - retries: " + req.retries.toString())
    
    if (req.prompt.trimAsciiStart().trimAsciiEnd().isEmpty()) {
      println("错误: prompt 为空")
      return (400, GenerateResponse(success: false, message: "prompt 不能为空"))
    }
    
    let maxRetries = if (req.retries <= 0) { 1i32 } else { req.retries }
    println("实际重试次数: " + maxRetries.toString())
    
    let (yarn, status) = ScriptService.generateYarn(req.prompt, maxRetries)
    
    if (status == "ok") {
      println("=== API 请求成功完成 ===")
      (200, GenerateResponse(success: true, yarn: yarn, message: "生成成功"))
    } else {
      println("=== API 请求失败 ===")
      println("失败原因: " + status)
      (422, GenerateResponse(success: false, yarn: yarn, message: status))
    }
  } catch (e: Exception) {
    println("=== API 请求异常 ===")
    println("异常信息: " + e.toString())
    (400, GenerateResponse(success: false, message: e.toString()))
  }
}
