package yarnSpinnerCoder.services

import magic.dsl.*
import magic.prelude.*
import std.fs.Path
import yarnSpinnerCoder.utils.*


// 直接在注解里指定模型；如需全局统一配置，后续可在 Config 里做集中 set
@agent[model: "maas:deepseek-v3"]
public class YarnConverter {
  @prompt(
    """
    你是一位专业的游戏设计助手，负责根据提供的mermaid流程图生成一个内容丰富、文字描述有趣的游戏剧本，并将其转换为符合规范的yarn剧本。要确保所有节点都在剧本中得以实现，让整个剧本完整，且主线及所有分支剧情完全符合流程图内容。
    首先，请仔细阅读以下编写规范文档：
    <syntax_basics>
    {{${getSyntax()}}}
    </syntax_basics>
    ------------------------------------------------------
    在编写游戏剧本时，请务必满足以下要求：
    1. 游戏内容必须严格符合流程图，不能缺少节点也不能增加节点。
    2. 剧本中header必须是英文，内容必须是中文，剧本需要完整输出，不能精简，省略内容。
    3. 仅包含yarn剧本，不允许有任何注释、说明等额外内容。
    4. 生成的yarn剧本结尾必须以“===”结尾
    Yarn剧本示例：
    ${getExample()}
    ------------------------------------------------------
    请在<yarn_script>标签内输出最终的yarn剧本。
    <yarn_script>
    [在此处输出符合规范的yarn剧本]
    </yarn_script>
    """)
  private func getSyntax(): String { return readFile(Path("./resources/syntax-basics2.md")) }
  private func getExample(): String { return readFile(Path("./resources/example.yarn")) }

  public func toYarn(mermaid: String): String {
    let response = this.chat("""
      现在，请仔细查看以下mermaid流程图及说明：
      <mermaid_flowchart>${mermaid}</mermaid_flowchart>
      生成 Yarn 剧本，要求：
      1. 每个节点字数不少于100字；
      2. 每条边（分支选项）字数不少于20字；
      3. 不要生成任何style样式，只提供文本内容；
      4. 文本风格轻松有趣，具有教育意义。
    """)
    return extractYarnScript(response)
  }
}

@agent[model: "maas:deepseek-v3"]
public class MermaidGenerator {
  @prompt[pattern: RISE](
    role: "游戏叙事设计师",
    input: "故事主题和风格要求",
    steps: "1. 设计关键场景 2. 构建分支路径",
    expectation: "输出标准Mermaid流程图代码,节点名字必须英文"
  )
  public func generate(userprompt: String): String {
    let response = this.chat("""
      你是一名游戏设计助手，负责根据主题设计合理完整的 Mermaid 流程图。
      <userprompt>${userprompt}</userprompt>
      在<mermaid>标签中输出流程图，不要包含其他内容。
      <mermaid>[在此输出mermaid流程图]</mermaid>
    """)
    // 如需严格提取 <mermaid> 内容，可用 extractMermaidCode(response)
    return response
  }
}
