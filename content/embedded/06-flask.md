# 6. Flask를 활용한 센서 제어

Flask 웹서버로 LED를 제어하고(라우팅 · 쿼리스트링 · HTML/JS), 프로세스 · cron · daemon으로 프로그램을 관리하고, 공공데이터 API로 날씨를 받아온다.

{: .참고 }
> 이 강의의 실습 코드는 전부 라즈베리파이 `~/final` 에 들어 있다. 각 실습 끝에 **Pi 에서 볼 파일**을 적어 두었다.
> 실행은 `~/final/py 파일.py` (모든 모듈이 깔린 파이썬).

## Flask 웹 프레임워크

파이썬에서 웹서버를 구축할 때 사용하는 대표적인 웹 프레임워크: **장고(Django)** 와 **플라스크(Flask)**

| | Django | Flask |
|---|---|---|
| 종류 | **풀스택** 웹 프레임워크 | **경량** 웹 프레임워크 |
| 특징 | 웹 프로그래밍에 필요한 모든 것이 종합적으로 갖춰짐 | 꼭 필요한 핵심 요소 외에는 필요할 때마다 직접 개발하거나 라이브러리를 찾아 추가 |
| 제공 | 인증과 권한, **ORM**, 템플릿 라이브러리, 로그 처리, 보안, 관리자 기능 | **WSGI 코어 + URL 라우팅 → werkzeug(벡자이그)**, **템플릿 출력 → jinja2** |

ORM (Object-relational mapping)
: 객체를 통해 간접적으로 데이터베이스 데이터를 다루게 함

WSGI (Web Server Gateway Interface)
: **웹서버와 웹 어플리케이션 간의 인터페이스**를 제공하는 파이썬 프레임워크

{: .시험 }
> Flask = **werkzeug** (WSGI 코어 + URL 라우팅) + **jinja2** (템플릿 엔진, Flask에 포함)

### Flask 설치 (가상환경)

```bash
$ mkdir Flask
$ cd Flask
$ python -m venv .venv            # 가상환경 생성
$ source .venv/bin/activate       # 가상환경 활성화
$ pip install paho-mqtt           # 가상환경에 paho-mqtt 설치
$ pip install RPi.GPIO            # 가상환경에 RPi.GPIO 설치
$ pip install flask               # 가상환경에 Flask 설치
$ deactivate                      # 가상환경 비활성화

$ cd Flask
$ source .venv/bin/activate
$ python app_start.py             # 가상환경에서 실행
$ deactivate
```

---

## [실습 1] Hello World 웹서버

### 코드 (app_start.py)

```python
from flask import Flask                  # flask 모듈에서 Flask 클래스를 가져옴

app = Flask(__name__)                    # flask 웹서버 객체 생성

@app.route("/")                          # route 데코레이터: "/" 요청 → 아래 뷰함수 호출
def helloworld():                        # 뷰함수
    return "Hello World"                 # 웹브라우저 <body>와 </body> 사이에 삽입됨

if __name__ == "__main__":
    app.run(host="0.0.0.0")              # flask 웹서버 실행
```

### 코드 리뷰

| 코드 | 의미 |
|---|---|
| `app = Flask(__name__)` | Flask 클래스 생성자는 인자 `__name__` 을 사용 |
| `@app.route("/")` | **route 데코레이터**. 클라이언트가 URL로 `/` 를 요청하면(`http://localhost:5000/`) 뷰함수 `helloworld` 호출 |
| `return "Hello World"` | 뷰함수는 클라이언트에게 response 해야 하므로 **return 문이 필수**. 문자열뿐 아니라 **JSON, HTML** 도 리턴 가능 |
| `app.run(host="0.0.0.0")` | 웹서버 실행. `0.0.0.0` 은 **라즈베리파이 자신의 IP 주소를 모를 때** 사용 (알면 실제 IP 입력 가능) |

{: .시험 }
> **`__name__` 의 의미**
>
> - `app_start.py` 가 **다른 파일에서 import** 되어 사용되면 → `__name__` 은 **파일명(모듈명)**
> - `app_start.py` 가 **직접 실행**되면 → `__name__` 은 **`"__main__"`**

- `@app.route("/helloworld")` 라면 → `http://localhost:5000/helloworld` 로 접속했을 때 `helloworld` 호출

### 실행 / 접속

```bash
$ python app_start.py
```

| 접속 위치 | 주소 |
|---|---|
| 라즈베리파이 내부 (Chromium) | `http://localhost:5000/` 또는 `http://127.0.0.1:5000/` 또는 `http://RPi_IP:5000/` |
| 외부 컴퓨터 (같은 네트워크) | `http://RPi_IP:5000/` (예: `http://192.168.137.243:5000/`) |

{: .중요 }
> **Flask 웹서버의 기본 포트 번호 = 5000**. `localhost` / `127.0.0.1` 은 **컴퓨터 자신의 IP 주소**를 의미한다.

**RPi IP 확인**: `ifconfig` → 유선이면 **eth0** 의 inet, WiFi면 **wlan0** 의 inet

---

## Flask 라우팅 (routing)

**Flask routing**: Flask에서 URL을 처리하는 방법으로 **URL 디스패치**라고 함. 사용자가 입력한 URL을 분석하여 **올바른 길로 안내(routing)**.

- 가장 간단한 방법은 **route 데코레이터**를 사용하는 것 → 데코레이터를 통해 뷰함수의 동작을 다른 형태로 수정하여 안내

## [실습 2] 여러 URL 라우팅

### 코드 (app_stary.py)

```python
from flask import Flask

app = Flask(__name__)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/on")
def led_on():
    return "LED ON"

@app.route("/led/off")
def led_off():
    return "LED OFF"

@app.route('/user/<name>')               # route 데코레이터
def index(name):                         # 뷰함수
    return "<h1>Hello World, {}!</h1>".format(name)

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

{: .참고 }
> Pi 에서: `~/final/01_flask_basic/01_hello.py`

---

## [실습 3] Flask로 LED 제어하기

### 배선

준비물: **220Ω 저항, LED**

| 라즈베리파이 | LED |
|---|---|
| **GPIO 4** | **+ 극** |
| **GND** | **− 극** |

### 코드 (app_stary_led.py)

```python
from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/on")
def led_on():
    GPIO.output(LED, GPIO.HIGH)
    return "LED ON"

@app.route("/led/off")
def led_off():
    GPIO.output(LED, GPIO.LOW)
    return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

접속: `/led/on`, `/led/off`, `/gpio/cleanup`

{: .참고 }
> Pi 에서: `~/final/01_flask_basic/02_led_fixed.py`

---

## 동적 라우팅 ① 산형괄호 `< >`

동적으로 변경되는 URL의 뷰함수를 사용하려면 **산형괄호 `<>` 를 이용해서 변수를 뷰함수로 전달**.

- 해당 변수가 URL로 전달되면 **뷰함수의 매개변수로 받아줘야** 함

## [실습 4] 산형괄호로 LED 제어

### 배선

[실습 3]과 동일 (**GPIO 4**, 220Ω, LED)

### 코드 (app_start_bracket.py)

```python
from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led/<state>")
def led(state):
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    else:
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

{: .주의 }
> `@app.route("/led/<state>")` 의 `state` 와 `def led(state):` 의 **매개변수 이름이 같아야** 한다.

{: .참고 }
> Pi 에서: `~/final/01_flask_basic/03_led_dynamic.py`

---

## 동적 라우팅 ② 쿼리스트링 (query string)

`http://localhost:5000/led?state=on` 처럼 **`?` 뒤에 오는 것을 쿼리스트링**이라고 함.

- **GET 방식**은 클라이언트 → 서버 요청 시 URL 내의 `?` 뒤 쿼리스트링으로 데이터 전송
- `파라미터=값` 형태, 파라미터가 여러 개면 **`&`** 로 연결

```
엔드포인트주소?파라미터=값&파라미터=값
```

- 서버로 전달되는 데이터는 flask의 **`request` 클래스의 `args` 객체**로 확인

{: .시험 }
> **GET 과 POST** — HTTP로 클라이언트에서 서버로 요청하는 방법
>
> | | 요청 정보 위치 |
> |---|---|
> | **GET** | URL 내의 **`?` 뒤 쿼리스트링** |
> | **POST** | **HTTP body** 에 포함 |

## [실습 5] 쿼리스트링으로 LED 제어

### 배선

[실습 3]과 동일 (**GPIO 4**, 220Ω, LED)

### 코드 (app_start_query_string.py)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led")
def led():
    state = request.args.get("state")    # URL 쿼리스트링으로 전달된 내용 확인
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    else:
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

접속: `http://localhost:5000/led?state=on`, `http://localhost:5000/led?state=off`

{: .주의 }
> `request` 를 쓰려면 **`from flask import Flask, request`** — import 빠뜨리기 쉽다.

## [실습 6] 쿼리스트링 에러 처리

### 코드 (app_start_query_string_error.py)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def helloworld():
    return "Hello World"

@app.route("/led")
def led():
    state = request.args.get("state", "error")   # (파라미터명, 파라미터가 없을 때 초기값)
    if state == "on":
        GPIO.output(LED, GPIO.HIGH)
    elif state == "off":
        GPIO.output(LED, GPIO.LOW)
    elif state == "error":
        return "Query string 'state' is not sent"
    else:
        return "Wrong query string is sent"
    return "LED " + state

@app.route("/gpio/cleanup")
def gpio_cleanup():
    GPIO.cleanup()
    return "GPIO CLEANUP"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

{: .시험 }
> **`request.args.get("state", "error")`** — 첫 번째 인자는 **요청 파라미터명**, 두 번째 인자는 **요청 파라미터가 없을 시 초기값**
>
> | 접속 | 결과 |
> |---|---|
> | `/led` (쿼리스트링 없음) | `Query string 'state' is not sent` |
> | `/led?abc=on` (state 없음) | `Query string 'state' is not sent` |
> | `/led?state=` (값 없음) | `Wrong query string is sent` (빈 문자열) |
> | `/led?state=abc` (잘못된 값) | `Wrong query string is sent` |
> | `/led?state=on` | `LED on` |

{: .참고 }
> Pi 에서: `~/final/01_flask_basic/04_led_query.py`, 파라미터 2개(`?pin=23&state=on`)는 `05_query_two.py`

---

## Flask + HTML · CSS · JavaScript 웹페이지

### 디렉토리 구성

```
home/
├── index.py
├── static/          ← 리소스(자원) 디렉토리: css, image, media 등
│   └── style.css
└── templates/       ← html 파일. view 렌더링 시 Flask가 여기서 html 호출
    └── index.html
```

view
: 화면에 출력되는 내용

렌더링
: 완성된 영상 및 화면을 만드는 과정

{: .중요 }
> **`render_template()` 함수**
>
> - **templates 디렉토리 내에 있는 html 문서**를 참조함
> - **Jinja2 템플릿 엔진**을 사용하여 html 문서 내에 코드 조각을 삽입해 웹페이지를 **동적으로** 생성

## [실습 7] 버튼으로 LED 제어하는 웹페이지

### 배선

[실습 3]과 동일 (**GPIO 4**, 220Ω, LED)

### 코드 (index.py)

```python
from flask import Flask, request
from flask import render_template
import RPi.GPIO as GPIO

LED = 4
app = Flask(__name__)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def home():
    return render_template("index.html")    # index.html 은 templates 디렉토리 내에 있어야 함

@app.route("/led/on")
def led_on():
    try:
        GPIO.output(LED, GPIO.HIGH)
        return "ok"
    except expression as identifier:
        return "fail"

@app.route("/led/off")
def led_off():
    try:
        GPIO.output(LED, GPIO.LOW)
        return "ok"
    except expression as identifier:
        return "fail"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

{: .주의 }
> 강의 코드의 `except expression as identifier:` 는 VSCode 자동완성 틀 그대로라 **실제 예외가 나면 NameError** 가 난다. 직접 칠 때는 **`except Exception:`** 으로 쓰자.

### 코드 (templates/index.html)

```html
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>HOME NETWORK</title>
    <link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>HOME IoT</h2>   <!-- div 태그는 웹페이지의 레이아웃(전체적인 틀)을 만들 때 사용 -->
        </div>
        <div class="main">
            <div>
                <button onclick="led_on()">LED ON</button>
            </div>
            <div>
                <button onclick="led_off()">LED OFF</button>
            </div>
        </div>
        <div id="result">
        </div>
    </div>
    <script>
        function led_on(){
            fetch("/led/on")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is running</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
        function led_off(){
            fetch("/led/off")
            .then(response => response.text())
            .then(data => {
                console.log(data);
                let result = document.querySelector("#result");
                if(data == "ok"){
                    result.innerHTML = "<h1>LED is stopping</h1>";
                }else{
                    result.innerHTML = "<h1>error</h1>";
                }
            });
        }
    </script>
</body>
</html>
```

### 코드 (static/style.css)

```css
body {
    background-color: antiquewhite;
}
.container {
    width: 700px;
    margin: 0 auto;              /* 상하 여백: 0, 좌우 여백: auto → 가운데 정렬 */
    text-align: center;
}
.main {
    display: flex;               /* CSS의 새로운 레이아웃 방식인 flexbox 사용 */
}
.main div {
    flex: 1;
}
.main div button {
    background-color: rgb(192, 114, 114);
    width: 150px;
    height: 80px;
    border-radius: 10px;
}
```

{: .참고 }
> Pi 에서: `~/final/02_flask_html/01_index_fetch.py` (+ `templates/index.html`, `static/style.css`)

### url_for 와 link

```html
<link rel="stylesheet" href="{{ url_for('static', filename='style.css') }}">
```

- Jinja2 템플릿 엔진이 `{{ }}` 부분을 flask의 **`url_for` 함수**로 처리하고 반환
- `url_for` 는 flask에서 **내부 링크를 만들 때** 사용 → 위의 경우 **`웹서버주소/static/style.css`** 와 같음
- `link rel` 은 현재 문서와 연결되는 아이템의 **관계**, `href` (hypertext reference) 는 연결되는 아이템의 **경로**

### AJAX 와 fetch

AJAX (asynchronous Javascript and XML)
: 웹 클라이언트가 웹서버에게 요청을 보내서 **비동기적으로** 새로운 정보를 가져올 수 있도록 하는 기술

fetch 함수
: AJAX의 일종으로 웹 클라이언트와 웹서버 간의 **비동기 통신** 시 사용하는 API

```javascript
fetch(url, [options])
```

| 인자 | 의미 |
|---|---|
| `url` | 접근하고자 하는 url |
| `options` | Method(POST, GET), header 등 선택 매개변수. **options를 쓰지 않으면 GET 방식**으로 요청 |

### 동작 순서

```javascript
fetch("/led/on")                              // ① 서버의 led_on() 호출
.then(response => response.text())            // ② 반환값을 Response 객체 response 로 받음 → 문자열로
.then(data => {                               // ③ response.text() 의 값("ok")을 data 로 받음
    console.log(data);
    let result = document.querySelector("#result");
    if(data == "ok"){
        result.innerHTML = "<h1>LED is running</h1>";
    }else{
        result.innerHTML = "<h1>error</h1>";
    }
});
```

{: .시험 }
> - fetch 함수는 **promise** 기술에 의해 별도의 콜백 함수 구현 없이, 요청 시 **pending(대기)** 하고 있다가 요청이 완료되면 **첫 번째 then** 을 통해 Response 객체인 `response` 로 받음
> - 서버에서 반환되는 값이 **문자열이면 `text()`**, **JSON이면 `json()`** 함수로 받음
> - **두 번째 then** 에서는 `response.text()` 의 반환값(즉, `"ok"`)을 `data` 로 받음

### 화살표 함수 (=>)

함수 이름이 없는 **익명 함수**로써 화살표(`=>`)를 사용하여 간단하게 함수 정의

| 형태 | 코드 |
|---|---|
| 매개변수 없음 | `() => {statement}` |
| 매개변수 1개 | `(x) => {statement}` 또는 `x => {statement}` |
| 매개변수 여러 개 | `(x,y,z) => {statement}` |
| 중괄호 없음 (실행문 한 줄) | `x => statement` |

```javascript
x => statement
// 위와 동일
x => {return statement};
// 위와 동일
function(x){
    return statement;
}
```

### CSS 문법

```css
selector {property1: value1; property2: value2;}
```

| 용어 | 의미 |
|---|---|
| **선택자** (selector) | **Tag, #id, .class** 로 객체를 특정 |
| **선언** | 선택자의 속성을 선언 (`속성: 속성값;`) |
| 속성 / 속성값 | 선언 속성 이름 / 선언 속성 값 |

### flexbox

효율적으로 요소를 **배치, 정렬, 분산**할 수 있는 방법을 제공하는 **CSS3의 새로운 레이아웃 방식**

- 구성: 부모 요소인 **flex container** + 복수의 자식 요소인 **flex item**
- 구현: 정렬하려는 **부모 요소에 `display: flex`** 선언

| 속성 | 0 | 1 / auto |
|---|---|---|
| **flex-grow** | container가 커져도 item 크기 유지 | **1**: container가 커지면 item도 커짐 |
| **flex-shrink** | container가 작아져도 item 크기 유지 | **1**: container가 작아지면 item도 작아짐 |
| **flex-basis** | **0**: 절대적 item → container 기준으로 크기 결정 | **auto**: 상대적 item → 콘텐츠 크기 기준 |

```css
.flex-item {
    flex: 1;          /* = flex: 1 1 0  (grow shrink basis) */
}
```

---

## Process

| | 의미 |
|---|---|
| **프로그램** (program) | 보조기억장치(HDD, SSD)에 존재하며 실행되기를 기다리는 **명령어(소스코드)와 정적인 데이터의 묶음** |
| **프로세스** (process) | 프로그램이 **CPU와 메모리를 사용하여 실행**되면 프로세스가 됨 (메모리에 적재되어 CPU를 통해 처리될 때) |

## [실습 8] 프로세스 확인과 종료

### 배선

[실습 3]과 동일 (**GPIO 4**, 220Ω, LED)

### 코드 (process.py)

```python
from flask import Flask, request
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)                   # BOARD는 커넥터 pin 번호 사용
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/led/<state>")
def led(state):
    if(state == "on"):
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    elif(state == "off"):
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"
    else:
        return "error"

if __name__ == "__main__":
    app.run(host="0.0.0.0")
```

{: .참고 }
> Pi 에서: `~/final/06_process_cron/01_process.py`

### Foreground 와 Background process

| | 설명 | 예 |
|---|---|---|
| **Foreground** | 터미널에서 **키보드로 표준입력**을 받아들여 **한 번에 하나씩** 실행되는 프로세스 | 로그인 직후의 쉘(bash). 쉘에서 vi를 실행하면 **vi가 foreground**, 쉘은 background |
| **Background** | 한 프로세스가 실행되는 동안 **뒤에서** 실행되는 프로세스 (리눅스는 multi-process 지원) | 오래 걸리는 파일 찾기를 background로 돌리고 다른 작업 |

```bash
$ command &              # background 로 실행
$ nohup command &        # 터미널이 종료되어도 background 로 계속 실행
```

{: .시험 }
> - 키보드로 표준입력을 받는 프로세스는 **한 순간에 하나밖에 없음**
> - 어느 한 터미널의 foreground 프로세스는 **다른 터미널에서는 background 프로세스**로 보임
> - 백그라운드 실행 = 명령어 끝에 **`&`**, 터미널 종료 후에도 유지 = **`nohup ... &`**

### ps — 실행 중인 프로세스 확인

| 명령 | 확인 대상 |
|---|---|
| `ps -f` | **foreground** 프로세스만 |
| `ps -ef` | **foreground + background** 모두 |
| `ps -ef` + `grep process.py` (파이프로 연결) | process.py 의 프로세스만 → **PID 확인** |

```bash
$ ps -ef | grep process.py
pi   1833  1531  7 12:16 pts/0  00:00:00 python process.py
```

| 항목 | 설명 |
|---|---|
| **UID** | User ID. 프로세스를 실행시킨 **소유자** |
| **PID** | Process ID. 실행된 프로세스에 부여된 **숫자** |
| **PPID** | Parent Process ID. 프로세스를 생성한 **부모 프로세스의 PID** |
| C | CPU 사용량 (현재는 사용되지 않는 필드) |
| STIME | 프로세스 **시작 시간** |
| TTY | 연결된 단말(터미널). **`?` 는 단말에 연결되어 있지 않음** |
| TIME | 사용된 **CPU 사용 시간** |
| CMD | 프로세스를 실행시키기 위해 사용된 **명령어** |

### netstat — 네트워크 상태 (포트로 PID 찾기)

```bash
$ netstat -nlpt
Proto Recv-Q Send-Q Local Address    Foreign Address  State   PID/Program name
tcp        0      0 0.0.0.0:5000     0.0.0.0:*        LISTEN  1833/python
```

### kill — 프로세스 종료

```bash
$ kill 1833              # PID 로 종료
$ kill -9 1833           # 강제 종료
```

- 프로세스를 실행시킨 터미널에서는 **Ctrl+c** 로도 종료 가능

{: .주의 }
> Flask 를 다시 실행했는데 **`Address already in use`** 가 나오면 → 이전 웹서버가 5000 포트를 잡고 있는 것.
> `netstat -nlpt` 또는 `ps -ef | grep 파일명` 으로 PID 찾아서 `kill`.

---

## cron

**cron**: 원하는 작업을 **주기적으로** 실행할 때 사용하는 유틸리티 (예: 매일 자정 백업, 매일 아침 7시 LED 작동). **crontab** 으로 스케줄 설정.

| 명령 | 설명 |
|---|---|
| `crontab -e` | 예약된 작업 **편집** |
| `crontab -l` | 예약된 작업 **리스트 출력** |
| `crontab -r` | 예약된 작업 **삭제** |
| `crontab -u 사용자명 -e/-l/-r` | 관리자가 해당 사용자의 작업을 편집/출력/삭제 |

### crontab 형식

```
* * * * *  수행할명령어
┬ ┬ ┬ ┬ ┬
│ │ │ │ └─ 요일 (0 - 6)  0:일요일, 1:월요일, …, 6:토요일
│ │ │ └─── 월 (1 - 12)
│ │ └───── 일 (1 - 31)
│ └─────── 시 (0 - 23)
└───────── 분 (0 - 59)
```

| 설정 | 의미 |
|---|---|
| `* * * * *` | **1분마다** |
| `15,45 * * * *` | 매시 **15분, 45분** |
| `*/10 * * * *` | **10분마다** |
| `0 2 * * *` | 매일 **02:00** |
| `30 */6 * * *` | 매일 6시간마다 (00:30, 06:30, 12:30, 18:30) |
| `30 1-23/6 * * *` | 매일 1시부터 6시간마다 (01:30, 07:30, 13:30, 19:30) |
| `0 8 * * 1-5` | **평일**(월~금) 08:00 |
| `0 8 * * 0,6` | **주말**(일, 토) 08:00 |

{: .시험 }
> 순서는 **분 시 일 월 요일**. 요일 **0 = 일요일**. `,` = 나열, `-` = 범위, `*/n` = n마다.

## [실습 9] cron으로 LED 1분마다 실행

### 배선

[실습 3]과 동일 (**GPIO 4**, 220Ω, LED)

### 코드 (led.py) — 1초 간격으로 5번 깜빡이고 종료

```python
# -*- encoding: utf-8 -*-
import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while(True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if(num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()
```

### crontab 등록

```bash
$ crontab -e
# 처음 실행하면 editor 선택 → 1. /bin/nano (easiest)

* * * * * python /home/pi/webapps/ch06/cron/led.py
```

{: .주의 }
> cron 에는 **절대 경로**로 적는다. 가상환경 파이썬을 쓰려면 `python` 대신 `/home/사용자/Flask/.venv/bin/python` 처럼 그 경로를 쓴다.

{: .참고 }
> Pi 에서: `~/final/06_process_cron/02_cron_led.py`

---

## daemon

**Daemon**: **부팅이 끝나면 백그라운드 프로세스로 시작되어 계속 실행**되는 프로그램 (네트워크 요청, 하드웨어 동작, 다른 프로그램에 반응하는 기능 담당)

## [실습 10] 부팅 시 LED 실행 (daemon)

### 코드 (led2.py)

```python
#!/usr/bin/env python
import RPi.GPIO as GPIO
import time

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

try:
    num = 0
    while(True):
        time.sleep(1)
        GPIO.output(LED, GPIO.HIGH)
        time.sleep(1)
        GPIO.output(LED, GPIO.LOW)
        num = num + 1
        if(num == 5):
            GPIO.cleanup()
            break
except KeyboardInterrupt:
    GPIO.cleanup()
```

led.py 와 같고 **첫 줄에 shebang** 만 추가됨.

### shebang (#!)

**sharp(#) + bang(!)** 의 합성어, **셔뱅**.

- `python led2.py` 가 아니라 **`./led2.py` 또는 `led2.py`** 처럼 프로그램 없이 스크립트를 실행하기 위해, 스크립트 **첫 번째 줄**에 실행할 프로그램의 경로를 설정
- `#!/usr/bin/python` 처럼 쓰면 경로가 시스템마다 다를 수 있음 → **`#!/usr/bin/env python`** 으로 쓰면 env 명령어가 **환경변수 `$PATH`** 에서 프로그램 경로를 찾아 실행

```bash
#!/usr/bin/env python        # 파이썬 스크립트
#!/usr/bin/env bash          # bash 스크립트

$ chmod +x led2.py           # 실행 권한 부여
$ chmod 755 led2.py          # (같은 것)
```

### /etc/rc.local 에 등록

1. 충돌을 피하기 위해 crontab 에 등록한 led 작업을 **삭제** (`crontab -e`)
2. `/etc/rc.local` 의 **`fi` 와 `exit 0` 사이**에 실행 명령어를 넣고, background 로 실행되도록 **끝에 `&`**

```bash
$ sudo nano /etc/rc.local

#!/bin/bash
...
fi
python /home/kjsung/iot/lec07/daemon/led2.py &      # python 으로 실행
exit 0
```

shebang 이 있으므로 `python` 없이도 가능:

```bash
/home/kjsung/iot/lec07/daemon/led2.py &
exit 0
```

3. rc.local 에 실행 권한 부여 후 재부팅

```bash
$ sudo chmod +x /etc/rc.local
$ sudo reboot
```

→ 부팅이 끝난 다음 LED가 5번 깜빡임. (부팅 도중 LED가 켜지는 것은 GPIO 포트 테스트라 신경 쓰지 않아도 됨)

{: .시험 }
> rc.local 3종 세트: **`fi` 와 `exit 0` 사이** / 명령어 끝에 **`&`** / **`sudo chmod +x /etc/rc.local`**
> shebang 으로 `python` 없이 실행하려면 스크립트에도 **`chmod +x`**

### [참고] daemon 과 시작 프로그램 설정 파일

| 파일 | 대상 | 시점 |
|---|---|---|
| **/etc/rc.local** | — | **부팅이 끝난 시점**에 daemon으로 실행될 프로그램 |
| /etc/profile | **전체** 사용자 | 로그인 시 |
| ~/.profile | **개별** 사용자 | 로그인 시 |
| /etc/bash.bashrc | **전체** 사용자 | 로그인 시 또는 새 터미널을 열 때 |
| ~/.bashrc | **개별** 사용자 | 로그인 시 또는 새 터미널을 열 때 |

{: .시험 }
> - **로그인 시**: `/etc/profile` → `/etc/bash.bashrc` → `~/.profile` → `~/.bashrc`
> - **새 터미널을 열 때**: `/etc/bash.bashrc` → `~/.bashrc`

---

## 공공데이터 활용

**공공데이터포털** (https://www.data.go.kr/): 공공기관이 생성 또는 취득하여 관리하는 공공데이터를 **한 곳에서 제공하는 통합창구**. 파일 데이터, **오픈 API**, 시각화 등으로 제공.

### 날씨 데이터 신청 순서

1. 공공데이터포털 회원가입 → 로그인
2. 검색창에 **"기상청_단기예보조회서비스"** 검색 → 클릭
3. "동의합니다" 체크 → **활용신청**
4. 마이페이지 → **오픈 API 활용** → "[승인] 기상청_단기예보조회서비스"
5. 서비스 정보에서 **참고문서 다운로드** + **일반 인증키 복사**
   - `단기예보조회서비스_API활용가이드.docx` → 요청 변수 ("[초단기실황조회] 상세기능명세")
   - `오픈API활용가이드_격자_위경도.xlsx` → 예보지점 **X, Y 좌표**

### 요청 변수 (초단기실황조회)

| 변수 | 의미 | 실습 값 |
|---|---|---|
| `serviceKey` | 서비스키 (일반 인증키) | `decoded_key` |
| `pageNo` | 페이지 번호 | `'1'` |
| `numOfRows` | 한 페이지 결과 수 | `'1000'` |
| `dataType` | 응답 자료 형식 | `'JSON'` |
| `base_date` | 발표 일자 | `'20261116'` |
| `base_time` | 발표 시각 | `'0600'` |
| `nx`, `ny` | 예보지점 X, Y 좌표 | `'63'`, `'110'` |

## [실습 11] 파이썬으로 현재 기온 확인

### 코드 (today_forecast.py)

```python
# -*- encoding: utf-8 -*-
import requests
import json
from urllib.parse import unquote
from pprint import pprint

url = 'https://apis.data.go.kr/1360000/VilageFcstInfoService_2.0/getUltraSrtNcst'
encoded_key = '여기에_일반인증키(Encoding)_붙여넣기'    # 일반 인증키(encoding)
decoded_key = unquote(encoded_key)                     # 일반 인증키(decoding)

# 요청변수(일반 인증키와 조회 날짜, 시간, 위치정보)를 이용한 초단기실황조회
params = {'serviceKey' : decoded_key, 'pageNo' : '1', 'numOfRows' : '1000', 'dataType' : 'JSON',
          'base_date' : '20261116', 'base_time' : '0600', 'nx' : '63', 'ny' : '110' }

response = requests.get(url, params=params)            # GET 방식으로 요청하여 response 를 받음

if (response.status_code >= 200) or (response.status_code < 300):   # HTTP request 가 성공한 경우
    r_dict = json.loads(response.text)    # JSON 문자열 → JSON 객체(딕셔너리)
    pprint(r_dict)                        # for debugging, pretty print of json data

    r_resultcode = r_dict["response"]["header"]['resultCode']
    r_item = r_dict["response"]["body"]["items"]["item"]

    if r_resultcode == '00':
        for item in r_item:
            if(item.get("category") == "T1H"):   # 기온(T1H)
                result = item
                break

        print(result)
        print("===================================================")
        print("Forecast date (YYMMDD): " + result['baseDate'])
        print("Forecast time (hhmm): " + result['baseTime'])
        print("Temperature (C): " + str(result['obsrValue']))
        print("===================================================")
```

### 실행 결과

```
{'baseDate': '20261116', 'baseTime': '0600', 'category': 'T1H', 'nx': 63, 'ny': 110, 'obsrValue': '4.4'}
===================================================
Forecast date (YYMMDD): 20261116
Forecast time (hhmm): 0600
Temperature (C): 4.4
===================================================
```

{: .중요 }
> - **`json.loads`**: JSON 객체의 **문자열** → JSON 객체(딕셔너리) / **`json.dumps`**: JSON 객체 → **문자열**
> - **`unquote`**: Encoding 인증키(`%2B`, `%2F`, `%3D` …)를 **Decoding 키로 변환**. requests 가 다시 인코딩하므로 decoded 키를 넣는다.
> - 응답 구조: `r_dict["response"]["header"]["resultCode"]` (**'00' = 정상**), `r_dict["response"]["body"]["items"]["item"]` (리스트)
> - `obsrValue` 는 문자열/숫자 → 출력할 때 **`str()`** 로 감싼다.

{: .주의 }
> - 강의 코드의 `(>= 200) or (< 300)` 은 **항상 참**이다. 올바르게는 **`and`** (`200 <= response.status_code < 300`).
> - `base_date` 를 **오늘 날짜**로 바꾸지 않으면 결과가 없다 (`resultCode` 가 '00'이 아님 → `result` 미정의 에러).
> - 초단기실황은 매시 정각 자료가 **약 40분 이후** 제공 → 현재 시각의 정각 자료가 없으면 1시간 전으로.
> - 인증키는 **본인 키**. 공개 저장소에 올리지 말 것.

### 초단기실황 자료구분코드 (category)

| 항목값 | 항목명 | 단위 |
|---|---|---|
| **T1H** | **기온** | ℃ |
| **RN1** | **1시간 강수량** | mm |
| UUU | 동서바람성분 | m/s |
| VVV | 남북바람성분 | m/s |
| **REH** | **습도** | % |
| **PTY** | **강수형태** | 코드값 |
| VEC | 풍향 | deg |
| **WSD** | **풍속** | m/s |

{: .시험 }
> 기온 = **T1H**, 습도 = **REH**, 풍속 = **WSD**, 1시간 강수량 = **RN1**, 강수형태 = **PTY**.
> `if item.get("category") == "REH":` 처럼 category만 바꾸면 다른 값도 꺼낼 수 있다.

{: .참고 }
> Pi 에서: `~/final/05_api/01_today_forecast.py`, 오늘 날짜로 base_date/base_time 만들기 `02_base_time.py`,
> 버튼(기온/풍속) + fetch 로 웹에 보여주는 퀴즈 답안 `~/final/20_past_exam/lec10_quiz/lec10_quiz_weather.py`
