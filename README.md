# yarn_spinner_coder - Yarn Spinner 文字冒险生成智能体

## 项目简介

yarn_spinner_coder 是一个基于**仓颉语言**开发的Yarn Spinner 文字冒险生成智能体，使用**CangjieMagic AI框架**和**Cjoy Web框架**，专门将主题描述自动转换为符合Yarn Spinner规范的交互式游戏剧本。

## 核心特性

### 🎯 智能剧本生成
- **主题解析**: 根据用户提供的主题自动生成完整的游戏剧本
- **流程图生成**: 自动创建Mermaid流程图来规划故事结构
- **剧本转换**: 将流程图转换为完整的Yarn Spinner剧本
- **内容丰富**: 每个节点不少于100字，分支选项不少于20字

### 🤖 AI驱动
- **多模型支持**: 基于华为云ModelArts的deepseek-v3模型
- **智能验证**: 自动验证生成剧本的语法正确性
- **迭代优化**: 支持多次生成直到满足质量要求
- **RESTful API**: 提供HTTP接口供外部系统调用

### 🛠️ 技术栈
- **编程语言**: 仓颉语言 (Cangjie Language) 1.0.0
- **AI框架**: CangjieMagic - 专为仓颉语言设计的AI Agent框架
- **Web框架**: Cjoy - 仓颉语言的轻量级Web服务框架
- **包管理**: cjpm (Cangjie Package Manager)
- **验证工具**: yarnflow (Yarn剧本语法验证)

## 项目结构

```
yarn_spinner_coder/
├── src/                    # 源代码目录
│   ├── main.cj            # 主程序入口
│   ├── api.cj             # API接口定义
│   ├── config.cj          # 应用配置
│   ├── services/          # 业务服务层
│   │   ├── script_service.cj  # 剧本生成服务
│   │   └── agents.cj      # AI Agent定义
│   └── utils/             # 工具类模块
│       ├── text_utils.cj  # 文本处理工具
│       ├── file_utils.cj  # 文件操作工具
│       └── validation_utils.cj  # 验证工具
├── resources/             # 资源文件
│   ├── example.yarn       # Yarn剧本示例
│   ├── result.yarn        # 生成的最终剧本
│   ├── syntax-basics2.md  # Yarn语法规范文档
│   └── yarnflow           # Yarn语法验证工具
├── cjpm.toml             # 项目配置文件
└── README.md             # 项目说明文档
```

## 核心模块

### 1. ScriptService (剧本生成服务)
- **功能**: 协调整个剧本生成流程
- **特点**: 支持重试机制，确保生成质量

### 2. MermaidGenerator (流程图生成器)
- **功能**: 根据给定主题生成标准Mermaid流程图
- **特点**: 使用RISE模式进行结构化提示

### 3. YarnConverter (剧本转换器)
- **功能**: 将Mermaid流程图转换为Yarn Spinner剧本
- **特点**: 支持中文内容生成，确保剧本结构完整

### 4. 工具类模块
- **文本提取**: 使用正则表达式精确提取代码块
- **文件操作**: 支持临时文件管理和结果保存
- **剧本验证**: 集成yarnflow进行语法验证

## API接口文档

### 基础信息
- **服务地址**: `http://localhost:4000`
- **内容类型**: `application/json`

### 1. 健康检查接口

#### GET /api/health
检查服务运行状态

**响应示例**:
```json
{
  "status": "ok",
  "ts": 1703123456789
}
```

### 2. 剧本生成接口

#### POST /api/generate
根据主题生成Yarn Spinner剧本

**请求参数**:
```json
{
  "prompt": "喜羊羊与灰太狼的冒险故事",
  "retries": 3
}
```

**请求字段说明**:
- `prompt` (必填): 剧本主题描述，不能为空
- `retries` (可选): 重试次数，默认为1，最小值为1

**成功响应** (HTTP 200):
```json
{
  "success": true,
  "yarn": "title: Start\ntags: \n---\n旁白: 阳光明媚的早晨...",
  "message": "生成成功"
}
```

**失败响应** (HTTP 400/422):
```json
{
  "success": false,
  "yarn": "",
  "message": "错误描述信息"
}
```

**HTTP状态码**:
- `200`: 生成成功
- `400`: 请求参数错误
- `422`: 生成失败（如验证不通过）

## 快速开始

### 环境要求
- 仓颉语言开发环境 (1.0.0+)
- CangjieMagic框架
- 华为云ModelArts API访问权限

### 安装依赖
```bash
# 暂不可用，需要手动安装，使用 cjpm.toml
cjpm install  
```

### 配置说明
在 `src/config.cj` 中配置您的ModelArts API密钥和端点：

```cangjie
public struct AppConfig { 
  var port: Int32 = 4000
  var modelName: String = "maas:deepseek-v3"
  var baseUrl: String = "https://api.modelarts-maas.com/v1"
  var apiKey: String = "您的API密钥"
  var debug: Bool = false
}
```

### 运行服务
```bash
cjpm run --name yarnSpinnerCoder
```

服务启动后将在 `http://localhost:4000` 提供API服务。

### 使用示例

#### 使用curl测试API
```bash
# 健康检查
curl http://localhost:4000/api/health

# 生成剧本
curl -X POST http://localhost:4000/api/generate \
  -H "Content-Type: application/json" \
  -d '{"prompt": "喜羊羊与灰太狼的冒险故事", "retries": 3}'
```

#### 使用JavaScript调用API
```javascript
const response = await fetch('http://localhost:4000/api/generate', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
  },
  body: JSON.stringify({
    prompt: '喜羊羊与灰太狼的冒险故事',
    retries: 3
  })
});

const result = await response.json();
if (result.success) {
  console.log('生成的剧本:', result.yarn);
} else {
  console.error('生成失败:', result.message);
}
```

## 技术架构

### Cjoy Web框架
- **轻量级**: 专为仓颉语言设计的Web服务框架
- **注解驱动**: 使用`@Get`、`@Post`等注解简化路由定义
- **类型安全**: 编译时检查HTTP接口类型
- **高性能**: 基于异步I/O的高性能实现
- **JSON支持**: 内置JSON序列化/反序列化支持

### CangjieMagic AI框架
- **声明式DSL**: 使用`@agent`、`@prompt`注解定义AI Agent
- **AI集成**: 无缝集成多种AI模型和工具
- **工具生态**: 丰富的MCP工具支持
- **跨平台**: 支持多种操作系统和架构

### 仓颉语言优势
- **类型安全**: 编译时错误检查，减少运行时错误
- **内存安全**: 自动内存管理，无垃圾回收开销
- **高性能**: 接近C语言的执行效率
- **现代语法**: 支持模式匹配、泛型等现代语言特性

## 工作流程

1. **接收请求** - Cjoy框架接收HTTP请求
2. **生成流程图** - 使用MermaidGenerator根据主题创建Mermaid流程图
3. **转换剧本** - 使用YarnConverter将流程图转换为Yarn剧本
4. **验证优化** - 使用yarnflow验证语法，循环优化直到通过
5. **返回结果** - 返回生成的剧本或错误信息

## 应用场景

- **游戏开发**: 快速生成交互式游戏剧本和对话系统
- **教育内容**: 创建具有教育意义的互动故事和教学场景
- **原型开发**: 快速验证游戏剧情设计和用户体验
- **内容创作**: 辅助创作者生成结构化的故事内容
- **API服务**: 为其他应用提供剧本生成能力

## 错误处理

### 常见错误码
- `400 Bad Request`: 请求参数错误
- `422 Unprocessable Entity`: 生成失败或验证不通过
- `500 Internal Server Error`: 服务器内部错误

### 错误排查
1. 检查API密钥配置是否正确
2. 确认网络连接正常
3. 查看服务日志获取详细错误信息
4. 验证输入的主题描述是否合理

## 贡献指南

欢迎提交Issue和Pull Request来改进项目！

### 开发环境设置
1. 安装仓颉语言开发环境
2. 克隆项目并安装依赖
3. 配置API密钥
4. 运行测试确保环境正常

### 代码规范
- 遵循仓颉语言编码规范
- 添加适当的注释和文档
- 确保所有API接口都有完整的类型定义

## 许可证

本项目基于华为技术有限公司的许可证条款。

## 相关链接

- [仓颉语言官网](https://cangjie-lang.org/)
- [CangjieMagic框架文档](https://gitcode.com/Cangjie-TPC/CangjieMagic)
- [Cjoy Web框架](https://gitcode.com/Cangjie-TPC/cjoy)
- [Yarn Spinner官方文档](https://yarnspinner.dev/)
- [华为云ModelArts](https://www.huaweicloud.com/product/modelarts.html)
