

# 节点

所有对话都包含在节点中，一个文件可以包含一个或多个节点。

节点结构如下：
```
header
---
body
===
```
节点的头部与正文之间使用 `---` 分隔。
节点的末尾使用 `===` 终止。


## header

头部包含了包含任意多个节点元数据。
元数据为键值对，而机构如下：
```
key:value
```
每一个元数据键值对必须占用一行。


### title

定义节点的名称，所有节点必须有标题。

使用时形如：`title:nodename`。

> 需要注意，名称是大小写敏感的，并且在整个项目中必须唯一，可以是大小写字母和任意数字组合，但不能使用空格。


### tags

使用 `tags` 为节点附加一些额外的元数据，值是由空格分隔的单词列表。
与 `title` 不同，其值无需保证唯一。


## body

在 `---` 与 `===` 之间的内容是对话的正文。

### 对话

大多数的对话结构如下：
```
Player: Hey, Sally.
Sally: Oh! Hi.
Sally: You snuck up on me.
```

每句对话前的名字是可选的，也可以使用如下结构：
```
Hey, Sally.
Oh! Hi.
You snuck up on me.
```

如果对话前没有名字，你需要自己计算哪一行属于哪个角色。


#### 内联表达式

可以在对话的台词中嵌入表达式。使用 `{ }` 将表达式包裹。

例如，有一个变量 `$glod`，使用方式如下：
```
You have {$gold} gold pieces.
```

也可以使用更复杂的表达式。例如，进行数学计算：
```
If you had twice as much gold, you'd have {$gold * 2} gold pieces!
```

> 内两表达式可以与格式化函数一起使用，特别是需要使用本地化文本时。


### 选项

选择跳转至其他的节点。

格式如下：
```
<<jump Nodename>>
```

选项分为两部分，使用 `|` 分隔。第一部分是给用户显示的文本，第二部分是需要跳转的节点名称。节点名称必须是 **Yarn** 文件中的另一个节点，否则程序无法运行。

可以在选项中使用内联表达式。


### 跳转

让 `Yarn Spinner` 跳转至另外一个节点。

格式如下：
```
<<jump Nodename>>
```

`Yarn Spinner` 遇到该行后会立即开始运行指定的节点。


### 快捷选项

允许快速的创建分支对话选项，而无需使用新的节点。每个快捷选项使用 `->` 作为起始。

格式如下：
```
Where should we go next?
-> North
-> South
-> East
-> West
```

这个示例，在显示了 `Where should we go next?` 文本后，提供4个选项 `North`，`South`，`East`，`West`。


#### 快捷作用域

提供在选中对应的快捷选项后运行的语句。可以用于设置或更新变量。新语句必须位于对应选项的下方，并且需要缩进。

格式如下：
```
-> North
    It is cold to the north.
-> South
    You've heard that the weather to the south is sunny.
-> East
    You're not sure if the rumours of bandits to the east are true.
-> West

You continue your journey.
```

根据玩家的选择，将显示不同的内容：
* 选中 `North` 将显示对话内容 `It is cold to the north.`，之后再显示 `You continue your journey.` 。
* 如果选择 `South` 或 `East`，将会在 `You continue your journey.` 之前看到不同的内容。
* 如果选择 `West`，将只会看到 `You continue your journey.`。

> 缩进必须保持一致，否可能无法正常工作。


#### 快捷选项条件

通过条件控制在需要时显示选项。

格式如下：
```
-> Locked Trapdoor <<if $hasKey is true>>
-> North
-> South
-> East
-> West
```

示例中，选项 `Locked Trapdoor` 只有在变量 `$hasKey` 为 `true` 时才会显示出来供玩家选择。


### 变量

变量名使用 `$` 作为起始，并由字母和数字组合而成。变量名是大小写敏感的。
变量的作用域是全局的，所以变量会作用于所有文件的所有节点上。这意味着，可以在一个文件中声明变量，在另一个文件中使用。


#### 变量值

变量值的类型：数值、文本、布尔、null。


##### 设置值

使用 `set` 设置或更新变量的值。

格式如下：
```
<<set $var to 1>>
```

使用 `<<` 作为起始，紧跟 `set` 关键字，随后是变量名，然后是 `to` 关键字，之后是变量的值，最后使用 `>>` 作为结束。 

也可以使用 `=` 替代 `to` 关键字。

##### 数值类型

始终是小数（浮点数）。例如，变量设置为 `1`，获取到的是 `1.0`。

##### 文本类型

文本类型可以是任何内容，但必须使用引号 `"` 包裹。
所以 `<<set $var to "hello">>` 是有效的，而 `<<set $var to hello>>` 无效。


##### 布尔类型

布尔类型使用关键字 `true`、`TRUE`、`false`、`FALSE`。

> 注意，布尔类型的值是大小写敏感的，`<<set $var to true>>` 是正确的，`<<set $var to True>>` 是无效的。


### 条件语句

条件语句可以根据逻辑，创建不同的分支对话和事件。

格式如下：
```
<<if $money > 1>>
	I would like a horse please.
	<<set $money to $money - 2>>
	<<set $hasHorse to true>>
<<elseif $money eq 1 >>
	Just a drink thanks.
	<<set $money to $money - 1>>
<<else>>
	Drat, I can't afford anything.
<<endif>>
```

上面的示例中，当 `$money` 等于 `1` 时，会显示 `Just a drink thanks.` 对话，

条件语句中，分支内容的缩进不是必须的，只是为了更好的可读性。


#### if, elseif, else, endif


#### 表达式

条件语句中的表达式最终会计算为 `true` 或 `false`。
所有表达式都遵循相同的模式，即一个子表达式后跟一个运算符，然后是另一个子表达式。
```
<<if ($counter + 1) >= ($max - 2)>>
```

##### 逻辑运算符

大多数逻辑运算符拥有多种写法：

* 相等：`eq` 或 `is` 或 `==`
* 不相等：`neq` 或 `!`
* 大于：`gt` 或 `>`
* 小于：`lt` 或 `<`
* 小于等于：`lte` 或 `<=`
* 大于等于：`gte` 或 `>=`
* 布尔或：`or` 或 `||`
* 布尔异或：`xor` 或 `^`
* 布尔取反：`!`
* 布尔与：`and` 或 `&&`

##### 数学运算符

* 加：`+`
* 减：`-`
* 乘：`*`
* 除：`/`
* 取余：`%`
* 括号：`(` 和 `)`

##### 运算顺序

`Yarn Spinner` 遵循标准的运算顺序，当运算符拥有相同的运算顺序时，又回到从左到右的顺序。
运算顺序如下：

1. 括号
2. 布尔取反
3. 乘、除、取余
4. 加、减
5. 小于等于、大于等于、小于、大于
6. 等于、不等于
7. 布尔与、布尔或、布尔异或


### 指令

指令是一种向 `Yarn Spinner` 反馈需要处理的事件的方式。经常用来触发成就，或者移动人物或相机。

指令是以 `<<` 为起始，然后是需要发送给的任何文本，最后是结束符 `>>`。

示例如下：
```
<<move camera left>>
<<unlockAchievement beganAdventure>>
```

指令本身不会有任何作用，需要自己处理这些消息。
可以使用内联表达式。

详细参考 [指令](./指令.md)


### 本地化标记

本地化标记是一种标记本地化对话行的方式。如果你的游戏不需要做本地化，你可以不使用他。
每个标记使用 `#` 作为起始，然后是 `line` 关键字和一个自动生成的值。

```
#line:a8e70c
```

标记始终位于行尾，不应该手动对其创建或编辑。标记被添加在对话行、快捷选项、选项的末尾。

```
Player: Hey. #line:a8e70c
Sally: Oh! Hi. #line:2dc39b

[[See you later.|Sally.Exit]] #line:0facf7
```


### 格式化函数

格式化函数用于根据变量的值调整行。

举个例子，如果你想说 "I have 1 apple"，其中的单词 "apple" 在英语中根据你有1个苹果还是2个苹果而改变。格式化函数允许你切换单词。

格式化函数在本地化上非常有用。

格式化函数使用 `[` `]` 作为开始于结束标识。在这些括号中，指定要使用的特定函数，然后指定要使用的类别和替换项的列表。

> 格式化函数语法类型 [Unreal](https://docs.unrealengine.com/en-US/Gameplay/Localization/Formatting/#argumentmodifiers)，[Unity](https://docs.unity3d.com/Packages/com.unity.localization@0.2/manual/index.html#plural-support) 和 Unicodes 的 [MessageFormat](https://messageformat.github.io/messageformat/)。

有三种格式化函数可用：`select`，`plural` 和 `ordinal`。


#### select

允许变量的值在一组固定的选项中选择。

```
[select {$value} option1="replacement1" option2="replacement2"]
```

根据提供的变量的值，选择其他的替换。上面的例子中，若 `$value` 的值是 `option1` 则插入文本 `replacement1`；如果 `$value` 的值是 `option2` 则插入文本 `replacement2`。选择的数量是没有限制的。如果 `$value` 的值没有对应的选项则会插入一个错误值。

> `select` 函数不查找特定的值，而是一个通用的文本替换工具。


当你需要根据性别使用不同的词时，会非常有用。

例如，使用变量 `$gender` 保存人物的性别，使用 `m` 值代表男性，`f` 值代表女性，或 `nb` 代表无性别。 
```
I haven't seen [select {$gender} m="him" f="her" nb="them"].
```


#### plural 和 ordinal

`plural` 和 `ordinal` 格式化函数依据当前语言，将一个数字对应至其复数类型。

不同的语言使用不同的复数规则。在英语（或其他一些语言）中有两种复数类型：如果一个整数是1，它就是一个单数，否则是复数。

这些格式化函数允许你传入变量，并根据复数类型选择需要显示的文本：
* `plural` 函数选择数字的基数复数类型，用于计数值："1 apple"，"2 apples" 诸如此类。
* `ordinal` 函数选择数字的序数复数类型，用于排序值："1st"，"2nd" 等。

`plural` 和 `ordinal` 函数可用的复数类型：`zero`，`one`，`two`，`few`，`many`，和 `other`

> 不同的语言拥有不同的复数类型，当本地化包含复数或序数时，需要使用适当的目标语言的复数类型。

为数字选择复数类的规则是派生至 [Unicode's CLDR](https://www.unicode.org/cldr/charts/36.1/supplemental/language_plural_rules.html) 。运行时使用的特定规则由 [Dialogue Runner](./Compoments/Dialogue_Runner.md) 的本地语言属性确定。


##### plural

`plural` 格式化函数根据输入值的基数复数类选择文本。

举个例子，使用变量 `$apples` 表示玩家拥有多少个苹果：
```
You have {$apples} [plural {$apples} one="apple" other="apples"]
```

当 **dialogue runner** 的语言文本设置为英语时，会生成下面几种结果：
* $apple == 1: "You have 1 apple"
* $apple == 2: "You have 2 apples"
* $apple == 0: "You have 0 apples"


##### ordinal

`ordinal` 格式化函数根据输入值选择序数复数类。

举个例子，使用变量 `$race_position` 表示玩家在比赛中的位置：
```
I came in {$race_position}[ordinal {$race_position} one="st" two="nd" few="rd" other="th"] place!
```

当 **dialogue runner** 的语言文本设置为英语时，会生成下面几种结果：
* $race_position == 1: "I came in 1st place!"
* $race_position == 2: "I came in 2nd place!"
* $race_position == 3: "I came in 3rd place!"
* $race_position == 6: "I came in 6th place!"

##### 插值

在格式化函数中， `%` 字符将替换为原始值。
例如，“苹果数量”的示例中，可以用只使用数字方式表示复数：
```
You have [plural {$apples} one="an apple" other="% apples"]
```
在英语时，会生成下面几种结果：
* $apple == 1: "You have an apple"
* $apple == 2: "You have 2 apples"


### 标准示例

title: Party
---
<<declare $partyHats = 0>>
Partygoer A: We're having a party!
Partygoer B: Yeah, we are!
Partygoer A: Want a party hat?
    -> Yes, please!
        <<set $partyHats = $partyHats + 1>>
        Partygoer A: Here you go!
        Partygoer B: Look over here!
            <<jump OverHere>>
    -> No, thanks. I despise happiness. I relish misery.
        Partygoer A: We see that.
        Partygoer B: Why don't you go over there?
            <<jump OverThere>>
    -> I'd rather go over here...
        <<jump OverThere>>
===

title: OverHere
---
Partygoer C: Oh hi. Can I borrow a party hat? 
Partygoer C: I lost mine.
<<if $partyHats > 0>>
    Partygoer C: Looks like you can spare a hat.
        -> Sure, here you go.
            <<set $partyHats = $partyHats - 1>>
            <<jump OverThere>>
        -> No. Never. Absolutely not.
            <<jump OverThere>>
<<else>>
    Partygoer C: Oh, you don't have any to spare.
    Partygoer C: Cya around, I guess.
    <<jump Party>>
<<endif>>
===

title: OverThere
---
Partygoer D: Hi!
<<if $partyHats > 0 and $partyHats <= 2>>
    Partygoer D: You're definitely fun.
        -> Why?
            Partygoer D: You like party hats.
                -> Thanks! You're fun too.
                    <<jump Party>>
<<elseif $partyHats > 2>>
    Partygoer D: You have too many hats!
    Partygoer D: It really scares me.
        -> Sorry...
            <<jump Party>>
<<else>>
    Partygoer D: You should go party somewhere else in this party.
        -> Oh, bye, then...
            <<jump Party>>
<<endif>>
===
