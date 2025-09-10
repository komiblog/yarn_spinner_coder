package yarnSpinnerCoder

import std.core.*
import magic.config.Config

public struct AppConfig { 
  var port: Int32 = 4000
  var modelName: String = "maas:deepseek-v3"
  var baseUrl: String = "https://api.llm-maas.com/v1"
  var apiKey: String = "your_api_key"
  var debug: Bool = false
}

public class AppConfigLoader {
  public static func loadEnv(): AppConfig {
    return AppConfig()
  }

  public static func setModelConfig(cfg: AppConfig): Unit {
    Config.env["MAAS_API_KEY"] = cfg.apiKey
    Config.env["MAAS_BASE_URL"] = cfg.baseUrl
  }
}
