# DynamoRIO を用いた動的バイナリ軽装入門

研究室セミナー用に作成した DynamoRIO によるバイナリ軽装入門ハンズオン

## 達成目標

- C/C++言語に慣れよう
- バイナリ軽装について理解しよう
- ドキュメントを読む能力をつけよう
- VSCodeの拡張機能の便利さを体験しよう

## VSCodeの拡張機能の準備

1. (入れてない人は) VSCodeのインストール
2. Docker拡張機能のインストール
3. Docker内のファイルにアクセスできるかを確認
    - 拡張機能を使って適当に編集


## コンテナ立ち上げ

```sh
docker build . -t dynamo
docker run --privileged -it dynamo
```

## 開発

`/home/dynamouser/src`に自身が開発するコードがおいてあります．  
`/home/dynamouser/DynamoRIO`は動的バイナリ軽装エンジン「DynamoRIO」です．

開発の流れは以下のようになります．

1. `src/main.c`にコーディングを行う
2. cmakeによりビルドを行う
3. 解析対象のバイナリと合わせて実行する

以降では，「解析対象の前後に任意の文字列を入れる軽装」を実装していきます．

## コーディング

基本的なコードは以下のようになります．(最初に置かれている`src/main.c`と同じ内容)

```c
#include "dr_api.h"

DR_EXPORT void
dr_client_main(client_id_t id, int argc, const char *argv[])
{
    // implement me!
}

```

- DynamoRIOのライブラリである `dr_api.h` をインクルード
- DynamoRIOのmain関数的なポジションである `dr_client_main`を記述

この関数は解析対象バイナリの実行前に実行されます．  
つまり，`dr_client_main` に文字列を表示させるプログラムを書けば「解析対象の前に任意の文字列を入れる軽装」を実装できます．  
試しに以下のように表示します．(標準出力は `dr_printf` で行います)

```c
#include "dr_api.h"

DR_EXPORT void
dr_client_main(client_id_t id, int argc, const char *argv[])
{
    dr_printf("Analysis start!\n");
}

```

ここから「解析対象の後に任意の文字列を入れる軽装」を実装していきます．  
DynamoRIOにはいくつもの「イベント」というコールバック関数が定義されています．

- 基本ブロックに入る時
- プログラムから抜ける時
- 外部モジュールが読み込まれる時

プログラムから抜ける時のイベントは `dr_register_exit_event` で登録できます．  
以下のように書いてみましょう．

```c
#include "dr_api.h"

static void event_exit(void);

DR_EXPORT void
dr_client_main(client_id_t id, int argc, const char *argv[])
{
    dr_printf("Analysis start!\n");
    dr_register_exit_event(event_exit);
}

static void event_exit(void)
{
    dr_printf("Analysis finish!\n");
}

```

## ビルド

ビルドするためにCMakeを使います．  
`src/CMakeLists.txt`を見てみましょう．

```cmake
project(DynamoRIO)
cmake_minimum_required(VERSION 3.22)

add_library(main SHARED main.c)
find_package(DynamoRIO)
if (NOT DynamoRIO_FOUND)
  message(FATAL_ERROR "DynamoRIO package required to build")
endif(NOT DynamoRIO_FOUND)
configure_DynamoRIO_client(main)
```

DynamoRIO側でCMakeファイルが提供されているので，それに合わせて書いています．  
これを使ってビルドを以下の手順で行います．

1. ホームディレクトリに戻る
    - `cd /home/dynamouser`
2. ビルド用ディレクトリを作る
    - `mkdir build`
3. ビルド用ディレクトリの中でCMakeによるMakefile作成
    - `cd build`
    - `cmake -DDynamoRIO_DIR=$DYNAMORIO_HOME/cmake ../src`
4. Makefileによるビルド
    - `make`
5. `libmain.so`が出来上がる
    - `lib<プログラム名>.so`が出来上がる
    - CMakeの設定を直せば名前を変更可能

## 実行

作成した軽装ライブラリはDynamoRIOの`drrun`というバイナリに渡すことで実行されます．  
試しに`ls`を解析してみましょう．

```sh
$DYNAMORIO_HOME/bin64/drrun -c /home/dynamouser/build/libmain.so -- ls
```

実行後

```
# $DYNAMORIO_HOME/bin64/drrun -c /home/dynamouser/build/libmain.so -- ls
Analysis start!
CMakeCache.txt  CMakeFiles  Makefile  cmake_install.cmake  libmain.so  main.ldscript
Analysis finish!
```

`ls`の処理の前後に文字が軽装されていることが分かります．

## ミニ課題

### 2-1

DynamoRIOは基本的に任意コードを軽装できます．  
なので，文字列以外も出力できますし，外部ライブラリも軽装できます．  
「バイナリ実行前に日付を出力する軽装」を実装せよ．  
ただし，`main.c`に書くのではなく，新たに`print_time.c`を作成し，`libtime.so`を作成すること．

### 2-2

[公式ドキュメント](https://dynamorio.org/)を参照し，他のコールバックイベントを試しなさい．  
なるべく被らないことを期待します．

### 2-3

動的バイナリ軽装の他に，静的バイナリ軽装がある．  
それぞれの違いについて調べなさい．

> [!TIP]
> 動的バイナリ軽装だけでなく「静的バイナリ軽装」もあります．  
> 動的はコードを動かしながらリアルタイムで軽装を行います．  
> 静的はコードに追加処理を書き込み，リコンパイルして実行します．  
> それぞれがどんな使われ方をしているか，見てみると面白いです．
