package yarnSpinnerCoder

import cjoy.*
import cjoy.macros.*
import cjoy.middleware.*
import std.core.*

main(): Int64 {
  let cfg = AppConfigLoader.loadEnv()
  
  // 设置 magic 模型配置
  AppConfigLoader.setModelConfig(cfg)
  
  var joyCfg = JoyConfig()
  joyCfg.enableDebugLog = cfg.debug
  
  // 创建joy实例
  let joy = Joy.create(joyCfg)
  
  // 注册生成的handlers
  joy.router.use(ExceptionHandler())
  JoyHandlers.registerTo(joy)
  
  // 修正字符串拼接和类型转换
  let portStr = cfg.port.toString()
  var portUInt16 = UInt16(cfg.port)
  println("Server listening on 0.0.0.0:" + portStr)
  
  // 修正端口类型转换
  joy.run("0.0.0.0", portUInt16)
  return 0
}
