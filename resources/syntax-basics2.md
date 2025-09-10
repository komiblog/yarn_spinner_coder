# Yarn Spinner 2.3 语法速查与实践指南

本指南用于帮助 AI 生成符合 Yarn Spinner 2.3 的脚本。请严格遵守以下规则与示例。
Yarn 脚本文件扩展名为 .yarn，全部为纯文本。

## 1. 基本结构：节点、头部、正文、结束

每个对话由一个或多个“节点（node）”组成。节点结构：

```
header
---# Yarn Spinner 2.3 语法速查与实践指南

本指南用于帮助 AI 生成符合 Yarn Spinner 2.3 的脚本。请严格遵守以下规则与示例。
Yarn 脚本文件扩展名为 .yarn，全部为纯文本。

## 1. 基本结构：节点、头部、正文、结束

每个对话由一个或多个“节点（node）”组成。节点结构：

```
header
---
body
===
```

- header：一到多行“key: value”的元数据（最少必须有 title），value不能存在除下划线‘_’和中文冒号‘：’以外的特殊字符，如英文‘:’，‘/’等都不被允许。
- ---：正文起始分隔符（3 个连字符）。
- body：对话主体（台词、选项、指令、控制语句等）至少存在一个跳转语句。
- ===：节点结束分隔符（3 个等号）。

一个文件可包含多个节点，按顺序书写。游戏通常从名为 Start 的节点开始（可根据引擎配置变更）。

最小节点示例：
```
title: Start
---
Narrator: Hi, I'm the narrator!
===
```

节点命名规范：
- 必须以字母开头，可包含字母、数字、下划线。
- 不能包含空格、句点等其它符号。
- 在项目内全局唯一、区分大小写。

------------------------------------------------------------
## 2. 头部元数据：title、tags、其它自定义键

头部是若干行“key: value”的键值对，每行一条。常见键：
- title: 节点名（必需）
- tags: 以空格分隔的标签列表（可选）

示例：
```
title: Start
tags: intro tutorial
```

可自定义其它键（如 scene、location、difficulty 等），供你的游戏或工具读取：
```
title: Shop_Entrance
scene: Town
location: Market
```

------------------------------------------------------------
## 3. 注释、空白与缩进

- 单行注释：以 // 开头
- 块注释：/* ... */

示例：
```
// This is a single-line comment
/*
  This is a block comment
*/
```

空白与缩进约定：
- 缩进对“快捷选项作用域（见第 8 节）”至关重要：子内容必须缩进。
- 建议用空格缩进，保持同一层级的缩进一致（不要混用不同宽度）。

------------------------------------------------------------
## 4. 对话行与说话人

对话行是最常见的内容。两种形式：
1) 带说话人：
```
Mae: Welcome home, Mae.
```

2) 不带说话人（系统或旁白）：
```
The wind is whispering.
```

- 说话人名写在冒号前，冒号后紧跟空格与文本。
- 文本可包含括号表达舞台指示（仅作为文本，是否处理由游戏决定）。

------------------------------------------------------------
## 5. 内联表达式与转义

在对话行中可以嵌入表达式，使用花括号包裹：
```
You have {$gold} gold pieces.
If doubled: {$gold * 2}.
```

字符串中的基本转义（常见）：
- \" 双引号
- \\ 反斜杠
- \n 换行
- \t 制表

示例：
```
Narrator: He said \"Hello\" to everyone.
```

注意：内联表达式最终会被替换成文本输出；表达式中可使用变量、运算符、函数等（见后续章节）。

### 5.1 在台词中展示“编程代码/花括号/方括号”时的转义规则（重要）

- 花括号 {} 在 Yarn 中会被当作“内联表达式”的界定符；若你只是想显示一段代码中的字面花括号，必须转义：
  - 输出字面 { 用 {{ 表示
  - 输出字面 } 用 }} 表示
- 方括号 [] 在 Yarn 中可能被解析为“格式化函数/局部标记”的起始；若需字面显示，也要转义：
  - 输出字面 [ 用 [[ 表示
  - 输出字面 ] 用 ]] 表示

错误示例（将被解析为表达式，导致语法错误）：
```
title: OOP
---
导师：学习类和对象的概念：class Player { $health = 100 }。
<<jump Graduation>>
===
```

正确示例 A（保留花括号，使用转义）：
```
title: OOP
---
导师：学习类和对象的概念：class Player {{ $health = 100 }}。
<<jump Graduation>>
===
```

正确示例 B（若不需要展示花括号，可去掉它们）：
```
title: OOP
---
导师：学习类和对象的概念：class Player  $health = 100 。
<<jump Graduation>>
===
```

更多代码展示示例：
```
导师：JSON 示例：{{ "hp": 100, "mp": 50 }}
导师：C 函数：void tick() {{ /* ... */ }}
导师：数组字面量：[[1, 2, 3]]    // 显示 [1,2,3]
```

生成脚本时的建议：
- 面向对象/数据结构等示例，尽量把花括号与方括号按上述方式转义；否则 Yarn 会把它们当作语法而非文本。
- 不要在代码示例里使用 << >> 或 -> 这些 Yarn 专用符号；若一定要展示，建议加空格或用注释提醒，或改用“中文全角符号”来避免误解析。

------------------------------------------------------------
## 6. 变量系统：declare/set、类型与表达式

变量以 $ 开头，命名规范与节点相似（字母打头，可含字母数字下划线，区分大小写）。

声明变量（推荐在首次使用前声明）：
```
<<declare $characterName = "Player">>
<<declare $gold = 100>>
<<declare $hasKey = false>>
```

设置变量：
```
<<set $characterName = "Bruce">>
<<set $gold = $gold + 10>>
<<set $hasKey = true>>
```
也可用 to 关键字：
```
<<set $gold to $gold - 1>>
```

类型（Yarn 2.3 常用三类）：
- 数值（number）：1、2.5、-3 等（在内部通常按浮点数处理）
- 文本（string）："hello"
- 布尔（boolean）：true 或 false

类型约束与表达式：
- 变量类型由首次声明的值确定，之后 set 必须赋相同类型的值。
- 表达式须类型一致，如 "hello" + 1 无效。
- 常用运算符（同义写法均可）：
  - 相等：eq / is / ==
  - 不等：neq / !=
  - 大于/小于：gt(>) / lt(<)
  - 大于等于/小于等于：gte(>=) / lte(<=)
  - 逻辑与/或/异或：and(&&) / or(||) / xor(^)
  - 逻辑非：not / !
  - 算术：+ - * / %
  - 括号：()

运算优先级（高 → 低）：
1. 括号
2. 逻辑取反
3. 乘、除、取余
4. 加、减
5. 大小比较（<、<=、>、>=）
6. 等于、不等于
7. AND、OR、XOR

------------------------------------------------------------
## 7. 分支与条件：if / elseif / else / endif

条件控制语句用于显示不同的分支内容：
```
<<if $charName is "Bruce">>
  Narrator: I'm Bruce, too!
<<elseif $charName is "Notbruce">>
  Narrator: That's a... special name.
<<else>>
  Narrator: Nice to meet you anyway.
<<endif>>
```

要点：
- if/elseif 后面跟一个最终能计算为布尔值的表达式。
- else 可选。
- endif 必须成对结束。
- 缩进不是语法必须，但强烈建议用于可读性。

------------------------------------------------------------
## 8. 选项（快捷选项）与选项作用域

快捷选项（Shortcut Options）以 -> 开头，表示向玩家展示的可选内容：

```
Narrator: What do you think?
    -> It's alright, I guess.
        Narrator: Well, that's not very nice.
        Narrator: I'm trying my best here.
    -> It's great. I love it.
        Narrator: Oh, you're too kind.
        Narrator: I'm just doing my job.
```

规则与要点：
- 选项文本行以 "-> " 起始。
- 选项的“子内容（作用域）”必须比选项行缩进更深；该作用域在玩家选择该选项后执行。
- 可以嵌套选项（多级缩进）。
- 同一组选项的缩进层级必须一致；混乱缩进会导致解析错误或逻辑错误。
- Yarn 会把该组选项“全部”提供给宿主（引擎/游戏），由宿主决定如何显示“不可用”的选项（见下一条“条件选项”）。

条件选项：在选项末尾追加 <<if 表达式>>
```
Guard: You're not allowed in!
-> Sure I am! The boss knows me! <<if $reputation > 10>>
-> Please?
```
- 表达式为 false 时，该选项被标记为“不可用”。宿主可选择隐藏或以不可选方式显示（Try Yarn Spinner 会显示带删除线的不可用选项）。

------------------------------------------------------------
## 9. 跳转：<<jump NodeName>>

用于从当前节点跳转到另一个节点。示例：
```
title: Start
---
Narrator: Choose your path.
    -> Be polite.
        <<jump Love>>
    -> Be rude.
        <<jump Alright>>
===

title: Love
---
Narrator: Oh, you're too kind.
===
```

要点：
- 语法：<<jump NodeTitle>>
- NodeTitle 必须是同一 .yarn 文件或可见范围内存在的节点标题，否则运行时报错。
- 跳转发生后，Yarn 立即在目标节点继续执行（通常视为“切换到新场景”）。

（注：Yarn Spinner 还存在 call/return 等高级控制语句的版本差异，本指南不展开，生成脚本时请优先使用 jump 实现节点间的流转。）

------------------------------------------------------------
## 10. 指令（commands）

以 << 和 >> 包裹的“非控制指令”，用于向游戏发送事件或动作，示例：
```
<<move camera left>>
<<unlockAchievement beganAdventure>>
```

规则：
- 指令本身不会在 Yarn 内产生效果，宿主需监听并执行。
- 指令内部可以包含内联表达式（值会被替换为文本）：
```
<<giveItem {$itemId} {$count}>>
```

------------------------------------------------------------
## 11. 内置函数与格式化函数

内置函数（常见）：
- visited(string nodeName) -> bool
- visited_count(string nodeName) -> number
- random() -> 0..1 的随机小数
- random_range(number a, number b) -> [a, b] 的随机整数
- dice(number sides) -> [1, sides] 的随机整数
- round(number n), round_places(number n, number places)
- floor(number n), ceil(number n)
- inc(number n) -> n+1
- dec(number n) -> n-1
- decimal(number n) -> n 的小数部分
- int(number n) -> 取整（趋零）

示例：
```
<<if dice(6) == 6>>
    You rolled a six!
<<endif>>

Gambler: My lucky number is {random_range(1,10)}!
```

格式化函数（用于本地化与形态变化）：select、plural、ordinal
- 语法形如（内联表达式中使用）：
```
[select {$gender} m="him" f="her" nb="them"]
[plural {$apples} one="apple" other="apples"]
[ordinal {$rank} one="st" two="nd" few="rd" other="th"]
```
- 若需显示字面方括号，请用 [[ 与 ]] 转义。
- 在英文环境下，plural/ordinal 根据规则选择对应词形；% 在格式化函数中代表原值。

------------------------------------------------------------
## 12. 本地化标记（line tags）

每行可附带自动生成的本地化标记（不要手动撰写）：
```
Player: Hey. #line:a8e70c
Sally: Oh! Hi. #line:2dc39b
```

快捷选项、选项等也可能带有 line tag：
```
[[See you later.|Sally.Exit]] #line:0facf7
```

这些标记用于导出与对齐本地化文本。生成脚本时不要手写或更改它们。

------------------------------------------------------------
## 13. 完整范例

单节点 + 选项：
```
title: Start
---
Narrator: Hi, I'm the narrator for this beginner's guide!
Narrator: I'm talking to you with Yarn Spinner!
Narrator: What do you think of all this, then?
    -> It's alright, I guess.
        Narrator: Well, that's not very nice.
        Narrator: I'm trying my best here.
    -> It's great. I love it.
        Narrator: Oh, you're too kind.
        Narrator: I'm just doing my job.
===
```

多节点 + 跳转 + 嵌套选项 + 变量与条件：
```
title: Start
---
<<declare $charName = "Player">>
Narrator: What's your actual name, anyway?
    -> My name is Bruce.
        <<set $charName = "Bruce">>
        <<jump Branch_Bruce>>
    -> My name is Notbruce.
        <<set $charName = "Notbruce">>
        <<jump Branch_Not>>
    -> My name doesn't matter...
        Narrator: Ah, nice to meet you, {$charName}!
        <<jump End>>
===

title: Branch_Bruce
---
Narrator: I'm Bruce, too!
Narrator: What a coincidence!
    -> Be friendly
        Narrator: Great to meet you, {$charName}.
    -> Be cold
        Narrator: Fine.
<<jump End>>
===

title: Branch_Not
---
Narrator: That seems like a strange name, but I won't judge.
    -> Apologize
        Narrator: That's better.
    -> Double down
        Narrator: Well, I never!
<<jump End>>
===

title: End
---
Narrator: Goodbye, {$charName}!
===
```

------------------------------------------------------------
## 14. 常见错误与检查清单

- 节点结构是否完整：头部→---→正文→===，顺序与标记正确。
- 是否为每个节点提供了 title，且全局唯一、命名合法。
- 选项的作用域是否正确缩进；同层选项缩进是否一致。
- 条件语句是否正确闭合：if / elseif / else / endif 成对匹配。
- 变量是否先 declare 后使用；set 是否保持类型一致。
- 内联表达式是否用 {...} 包裹；字符串转义是否正确（尤其是引号与反斜杠）。
- 当台词需要展示代码片段时，是否对花括号/方括号做了转义（{{ }}、[[ ]]）。
- jump 的目标节点是否存在，名称是否完全匹配（区分大小写）。
- 指令是否按 <<command ...>> 书写；是否由宿主处理。
- 若使用格式化函数，键名 one/other 等是否完整、拼写正确。
- 输出是否需要本地化标记（一般由工具生成，不要手写）。

------------------------------------------------------------
## 15. 生成脚本时的规范要求

当你生成 Yarn 2.3 脚本时，请务必：
- 每个文件可包含多个节点，但每个节点必须包含：
  - 至少一个头部键：title: NodeName
  - 正确的分隔符 --- 与 ===
- 当需要提供分支对话时，优先使用“快捷选项”：
  - 选项用 "-> " 起始
  - 选项子内容必须“缩进”
  - 同组选项缩进一致
- 当需要条件显示某个选项时，在选项末尾追加 <<if 表达式>>。
- 节点之间跳转统一使用 <<jump NodeName>>。
- 使用变量时：
  - 在首次使用前 <<declare $var = 初值>>
  - 仅用 <<set>> 更新，保持类型一致
- 在台词中嵌入值统一使用内联表达式 { ... }。
- 当需要展示编程语言片段时，务必将花括号 {} 写成 {{ }}，方括号 [] 写成 [[ ]]，否则将被解析为表达式/格式化函数导致报错。
- 复杂分支建议拆分多个节点，避免在单节点中过多嵌套。
- 为可读性请加注释 // 或块注释 /* ... */，但不要改变功能性语句的缩进结构。
- 若需本地化，请保持行文本稳定，交由工具生成 #line:xxxx 标记。
body
===
```

- header：一到多行“key: value”的元数据（最少必须有 title）。
- ---：正文起始分隔符（3 个连字符）。
- body：对话主体（台词、选项、指令、控制语句等）。
- ===：节点结束分隔符（3 个等号）。

一个文件可包含多个节点，按顺序书写。游戏通常从名为 Start 的节点开始（可根据引擎配置变更）。

最小节点示例：
```
title: Start
---
Narrator: Hi, I'm the narrator!
===
```

节点命名规范：
- 必须以字母开头，可包含字母、数字、下划线。
- 不能包含空格、句点等其它符号。
- 在项目内全局唯一、区分大小写。

------------------------------------------------------------
## 2. 头部元数据：title、tags、其它自定义键

头部是若干行“key: value”的键值对，每行一条。常见键：
- title: 节点名（必需）
- tags: 以空格分隔的标签列表（可选）

示例：
```
title: Start
tags: intro tutorial
```

可自定义其它键（如 scene、location、difficulty 等），供你的游戏或工具读取：
```
title: Shop_Entrance
scene: Town
location: Market
```

------------------------------------------------------------
## 3. 注释、空白与缩进

- 单行注释：以 // 开头
- 块注释：/* ... */

示例：
```
// This is a single-line comment
/*
  This is a block comment
*/
```

空白与缩进约定：
- 缩进对“快捷选项作用域（见第 8 节）”至关重要：子内容必须缩进。
- 建议用空格缩进，保持同一层级的缩进一致（不要混用不同宽度）。

------------------------------------------------------------
## 4. 对话行与说话人

对话行是最常见的内容。两种形式：
1) 带说话人：
```
Mae: Welcome home, Mae.
```

2) 不带说话人（系统或旁白）：
```
The wind is whispering.
```

- 说话人名写在冒号前，冒号后紧跟空格与文本。
- 文本可包含括号表达舞台指示（仅作为文本，是否处理由游戏决定）。

------------------------------------------------------------
## 5. 内联表达式与转义

在对话行中可以嵌入表达式，使用花括号包裹：
```
You have {$gold} gold pieces.
If doubled: {$gold * 2}.
```

字符串中的基本转义（常见）：
- \" 双引号
- \\ 反斜杠
- \n 换行
- \t 制表

示例：
```
Narrator: He said \"Hello\" to everyone.
```

注意：内联表达式最终会被替换成文本输出；表达式中可使用变量、运算符、函数等（见后续章节）。

------------------------------------------------------------
## 6. 变量系统：declare/set、类型与表达式

变量以 $ 开头，命名规范与节点相似（字母打头，可含字母数字下划线，区分大小写）。

声明变量（推荐在首次使用前声明）：
```
<<declare $characterName = "Player">>
<<declare $gold = 100>>
<<declare $hasKey = false>>
```

设置变量：
```
<<set $characterName = "Bruce">>
<<set $gold = $gold + 10>>
<<set $hasKey = true>>
```
也可用 to 关键字：
```
<<set $gold to $gold - 1>>
```

类型（Yarn 2.3 常用三类）：
- 数值（number）：1、2.5、-3 等（在内部通常按浮点数处理）
- 文本（string）："hello"
- 布尔（boolean）：true 或 false

类型约束与表达式：
- 变量类型由首次声明的值确定，之后 set 必须赋相同类型的值。
- 表达式须类型一致，如 "hello" + 1 无效。
- 常用运算符（同义写法均可）：
  - 相等：eq / is / ==
  - 不等：neq / !=
  - 大于/小于：gt(>) / lt(<)
  - 大于等于/小于等于：gte(>=) / lte(<=)
  - 逻辑与/或/异或：and(&&) / or(||) / xor(^)
  - 逻辑非：not / !
  - 算术：+ - * / %
  - 括号：()

运算优先级（高 → 低）：
1. 括号
2. 逻辑取反
3. 乘、除、取余
4. 加、减
5. 大小比较（<、<=、>、>=）
6. 等于、不等于
7. AND、OR、XOR

------------------------------------------------------------
## 7. 分支与条件：if / elseif / else / endif

条件控制语句用于显示不同的分支内容：
```
<<if $charName is "Bruce">>
  Narrator: I'm Bruce, too!
<<elseif $charName is "Notbruce">>
  Narrator: That's a... special name.
<<else>>
  Narrator: Nice to meet you anyway.
<<endif>>
```

要点：
- if/elseif 后面跟一个最终能计算为布尔值的表达式。
- else 可选。
- endif 必须成对结束。
- 缩进不是语法必须，但强烈建议用于可读性。

------------------------------------------------------------
## 8. 选项（快捷选项）与选项作用域

快捷选项（Shortcut Options）以 -> 开头，表示向玩家展示的可选内容：

```
Narrator: What do you think?
    -> It's alright, I guess.
        Narrator: Well, that's not very nice.
        Narrator: I'm trying my best here.
    -> It's great. I love it.
        Narrator: Oh, you're too kind.
        Narrator: I'm just doing my job.
```

规则与要点：
- 选项文本行以 "-> " 起始。
- 选项的“子内容（作用域）”必须比选项行缩进更深；该作用域在玩家选择该选项后执行。
- 可以嵌套选项（多级缩进）。
- 同一组选项的缩进层级必须一致；混乱缩进会导致解析错误或逻辑错误。
- Yarn 会把该组选项“全部”提供给宿主（引擎/游戏），由宿主决定如何显示“不可用”的选项（见下一条“条件选项”）。

条件选项：在选项末尾追加 <<if 表达式>>
```
Guard: You're not allowed in!
-> Sure I am! The boss knows me! <<if $reputation > 10>>
-> Please?
```
- 表达式为 false 时，该选项被标记为“不可用”。宿主可选择隐藏或以不可选方式显示（Try Yarn Spinner 会显示带删除线的不可用选项）。

------------------------------------------------------------
## 9. 跳转：<<jump NodeName>>

用于从当前节点跳转到另一个节点。示例：
```
title: Start
---
Narrator: Choose your path.
    -> Be polite.
        <<jump Love>>
    -> Be rude.
        <<jump Alright>>
===

title: Love
---
Narrator: Oh, you're too kind.
===
```

要点：
- 语法：<<jump NodeTitle>>
- NodeTitle 必须是同一 .yarn 文件或可见范围内存在的节点标题，否则运行时报错。
- 跳转发生后，Yarn 立即在目标节点继续执行（通常视为“切换到新场景”）。

（注：Yarn Spinner 还存在 call/return 等高级控制语句的版本差异，本指南不展开，生成脚本时请优先使用 jump 实现节点间的流转。）

------------------------------------------------------------
## 10. 指令（commands）

以 << 和 >> 包裹的“非控制指令”，用于向游戏发送事件或动作，示例：
```
<<move camera left>>
<<unlockAchievement beganAdventure>>
```

规则：
- 指令本身不会在 Yarn 内产生效果，宿主需监听并执行。
- 指令内部可以包含内联表达式（值会被替换为文本）：
```
<<giveItem {$itemId} {$count}>>
```

------------------------------------------------------------
## 11. 内置函数与格式化函数

内置函数（常见）：
- visited(string nodeName) -> bool
- visited_count(string nodeName) -> number
- random() -> 0..1 的随机小数
- random_range(number a, number b) -> [a, b] 的随机整数
- dice(number sides) -> [1, sides] 的随机整数
- round(number n), round_places(number n, number places)
- floor(number n), ceil(number n)
- inc(number n) -> n+1
- dec(number n) -> n-1
- decimal(number n) -> n 的小数部分
- int(number n) -> 取整（趋零）

示例：
```
<<if dice(6) == 6>>
    You rolled a six!
<<endif>>

Gambler: My lucky number is {random_range(1,10)}!
```

格式化函数（用于本地化与形态变化）：select、plural、ordinal
- 语法形如（内联表达式中使用）：
```
[select {$gender} m="him" f="her" nb="them"]
[plural {$apples} one="apple" other="apples"]
[ordinal {$rank} one="st" two="nd" few="rd" other="th"]
```
- 在英文环境下，plural/ordinal 根据规则选择对应词形；% 在格式化函数中代表原值。

------------------------------------------------------------
## 12. 本地化标记（line tags）

每行可附带自动生成的本地化标记（不要手动撰写）：
```
Player: Hey. #line:a8e70c
Sally: Oh! Hi. #line:2dc39b
```

快捷选项、选项等也可能带有 line tag：
```
[[See you later.|Sally.Exit]] #line:0facf7
```

这些标记用于导出与对齐本地化文本。生成脚本时不要手写或更改它们。

------------------------------------------------------------
## 13. 完整范例

单节点 + 选项：
```
title: Start
---
Narrator: Hi, I'm the narrator for this beginner's guide!
Narrator: I'm talking to you with Yarn Spinner!
Narrator: What do you think of all this, then?
    -> It's alright, I guess.
        Narrator: Well, that's not very nice.
        Narrator: I'm trying my best here.
    -> It's great. I love it.
        Narrator: Oh, you're too kind.
        Narrator: I'm just doing my job.
===
```

多节点 + 跳转 + 嵌套选项 + 变量与条件：
```
title: Start
---
<<declare $charName = "Player">>
Narrator: What's your actual name, anyway?
    -> My name is Bruce.
        <<set $charName = "Bruce">>
        <<jump Branch_Bruce>>
    -> My name is Notbruce.
        <<set $charName = "Notbruce">>
        <<jump Branch_Not>>
    -> My name doesn't matter...
        Narrator: Ah, nice to meet you, {$charName}!
        <<jump End>>
===

title: Branch_Bruce
---
Narrator: I'm Bruce, too!
Narrator: What a coincidence!
    -> Be friendly
        Narrator: Great to meet you, {$charName}.
    -> Be cold
        Narrator: Fine.
<<jump End>>
===

title: Branch_Not
---
Narrator: That seems like a strange name, but I won't judge.
    -> Apologize
        Narrator: That's better.
    -> Double down
        Narrator: Well, I never!
<<jump End>>
===

title: End
---
Narrator: Goodbye, {$charName}!
===
```

------------------------------------------------------------
## 14. 常见错误与检查清单

- 节点结构是否完整：头部→---→正文→===，顺序与标记正确。
- 是否为每个节点提供了 title，且全局唯一、命名合法。
- 选项的作用域是否正确缩进；同层选项缩进是否一致。
- 条件语句是否正确闭合：if / elseif / else / endif 成对匹配。
- 变量是否先 declare 后使用；set 是否保持类型一致。
- 内联表达式是否用 {...} 包裹；字符串转义是否正确（尤其是引号与反斜杠）。
- jump 的目标节点是否存在，名称是否完全匹配（区分大小写）。
- 指令是否按 <<command ...>> 书写；是否由宿主处理。
- 若使用格式化函数，键名 one/other 等是否完整、拼写正确。
- 输出是否需要本地化标记（一般由工具生成，不要手写）。

------------------------------------------------------------
## 15. 生成脚本时的规范要求

当你生成 Yarn 2.3 脚本时，请务必：
- 每个文件可包含多个节点，但每个节点必须包含：
  - 至少一个头部键：title: NodeName
  - 正确的分隔符 --- 与 ===
- 当需要提供分支对话时，优先使用“快捷选项”：
  - 选项用 "-> " 起始
  - 选项子内容必须“缩进”
  - 同组选项缩进一致
- 当需要条件显示某个选项时，在选项末尾追加 <<if 表达式>>。
- 节点之间跳转统一使用 <<jump NodeName>>。
- 使用变量时：
  - 在首次使用前 <<declare $var = 初值>>
  - 仅用 <<set>> 更新，保持类型一致
- 在台词中嵌入值统一使用内联表达式 { ... }。
- 复杂分支建议拆分多个节点，避免在单节点中过多嵌套。
- 为可读性请加注释 // 或块注释 /* ... */，但不要改变功能性语句的缩进结构。
- 若需本地化，请保持行文本稳定，交由工具生成 #line:xxxx 标记。

请严格遵循本指南生成 Yarn 2.3 合法脚本。