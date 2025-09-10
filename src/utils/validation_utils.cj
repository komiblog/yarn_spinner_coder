package yarnSpinnerCoder.utils
import std.core.*

public class ValidationUtils {
  public static func requireOneFilled(mermaid: String, prompt: String): Unit {
    if (mermaid.trimAsciiStart().trimAsciiEnd().isEmpty() && prompt.trimAsciiStart().trimAsciiEnd().isEmpty()) {
      throw Exception("mermaid 与 prompt 至少提供一个")
    }
  }
}
