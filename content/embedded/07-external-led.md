# 7. 외부에서 LED 제어

TCP/IP · 포트 · DNS 개념, 고정 IP · 포트포워딩 · DMZ · DDNS 설정, Jinja2 템플릿으로 LED 3개를 제어하는 웹서버, VSCode 원격 접속과 디버깅.

## TCP/IP

**TCP/IP**: 인터넷에서 컴퓨터들이 서로 정보를 주고받는 데 사용되는 **프로토콜(통신 규약)**

### TCP/IP 4계층

| 계층 | 역할 | 프로토콜 |
|---|---|---|
| **응용 계층** | — | FTP, HTTP, SMTP, telnet |
| **전송 계층** (transport) | **end-to-end** 간의 **신뢰성 있는 데이터 전송** | **TCP**, UDP |
| **네트워크 계층** (network) | **end-to-end** 간의 **연결** | **IP**, ICMP, ARP |
| **데이터 링크 계층** (data link) | **두 노드(인접 노드)** 간의 연결 및 신뢰성 있는 데이터 전송 | Ethernet |

| | 역할 |
|---|---|
| **IP** (internet protocol) | end-to-end 간의 **연결 설정** |
| **TCP** (transmission control protocol) | end-to-end 간에 **신뢰성 있는 데이터 전송**. 전달 과정에서 손상되거나 순서가 바뀐 데이터를 **교정하고 순서를 바로잡음** |

{: .시험 }
> **신뢰성 있는 전송의 범위**: 전송 계층(TCP) = **end-to-end 노드 간**, 데이터 링크 계층 = **인접(adjacent) 노드 간**

---

## IP 주소

| | IPv4 | IPv6 |
|---|---|---|
| 주소 공간 | **32비트** | **128비트** |
| 표기 | 8비트씩 **4부분, 10진수** (예: `123.123.73.1`) | 16비트씩 **8부분, 16진수** (예: `2001:0db8:85a3:08d3:1319:8a2e:0370:7334`) |
| 주소 수 | 2³² = 약 **43억** 개 | 2¹²⁸ = 3.4 × 10³⁸ 개 (거의 무한대) |
| 비고 | 현재 가장 많이 사용 | **IPv4 주소 고갈 문제** 해결을 위해 확장 |

### 공인 IP 와 사설 IP

| | 설명 |
|---|---|
| **공인 IP** | 공인 기관에서 인증한 공개형 IP. 외부에 공개되어 **다른 컴퓨터에서 검색 및 접근 가능**. 공유기를 사용하지 않는 대부분의 IP |
| **사설(내부) IP** | **외부에서 검색 또는 접근 불가능**. 공유기로 구성된 사설 네트워크 내 컴퓨터에 부여 |

- 공유기의 사설 IP가 `192.168.0.1` 이면 → 연결된 기기들의 사설 IP는 `192.168.0.2 ~ 192.168.0.254`

---

## Port 번호

IP 주소가 인터넷에서 **목적지 컴퓨터**를 찾는 주소라면, 포트 번호는 컴퓨터 내에서 동작하는 여러 프로그램 중 **어떤 프로세스에 접속할지 식별**하는 기능.

- 예) `www.naver.com:80` → `www.naver.com` 은 목적지 IP의 도메인 이름, **80** 은 HTTP 웹서버 포트
- **16bit** → 2¹⁶ = **65536** 개

| 구분 | 범위 | 설명 | 예 |
|---|---|---|---|
| **Well-known port** | **0 ~ 1023** | ICANN에서 잘 알려진 특정 프로그램용으로 할당 | **21 FTP, 22 SSH, 23 Telnet, 25 SMTP, 80 HTTP** |
| **Registered port** | **1024 ~ 49151** | 특정 용도로 등록 | 1433 MSSQL, 3306 MySQL, 3389 원격접속, **8080 HTTP 대체** |
| **Dynamic port** | **49152 ~ 65535** | 어느 프로그램이나 사용 가능 | — |

{: .시험 }
> 포트 번호는 **강제적으로 지정된 것이 아니므로** 다른 용도로 사용 가능. 이 수업에서 쓰는 포트: **SSH 22, HTTP 80, Flask 5000, MQTT 1883**

---

## DNS (domain name system)

**DNS**: 호스트의 **도메인 이름을 IP 주소로 맵핑(mapping)** 해 주는 시스템

- 사람이 이해하기 쉬운 도메인 이름(`www.naver.com`) → 컴퓨터가 읽을 수 있는 숫자 IP 주소(`125.209.222.141`)
- **DNS server**: 클라이언트가 도메인 이름에 대한 IP 변환을 요청하면 해당 IP 주소로 변환하여 알려줌

---

## 고정 IP 설정

### 1. RPi 의 IP 와 router(gateway) IP 확인

```bash
$ ifconfig        # 유선: eth0 의 inet, 무선(WiFi): wlan0 의 inet
$ route           # router(gateway) IP 확인
```

### 2. dhcpcd.conf 맨 마지막에 추가

```bash
$ sudo nano /etc/dhcpcd.conf
```

```
interface wlan0                          # 무선랜 wlan0, 유선랜 eth0
static ip_address=192.168.0.5            # 고정 IP: 앞에서 확인한 RPi IP
static routers=192.168.0.1               # 라우터 IP: 앞에서 확인한 router IP
static domain_name_servers=8.8.8.8       # DNS server IP (구글 DNS)
```

Ctrl+x → y 로 저장하고 나옴.

### 3. 재시작 후 확인

```bash
$ sudo reboot
$ ifconfig
```

{: .시험 }
> 고정 IP 설정 파일 = **`/etc/dhcpcd.conf`**, 항목 4개 = **interface / static ip_address / static routers / static domain_name_servers**

---

## 포트포워딩과 DMZ

`ifconfig` 로 **IP 주소**와 **MAC 주소**(네트워크 카드에 할당된 고유한 물리적 주소, `HWaddr` 또는 `ether` 에 표시) 확인.

| 기능 | 설명 |
|---|---|
| **포트포워딩** (port forwarding) | 공인 IP의 **특정 포트**로 접근하면 → 내부의 **특정 사설 IP의 특정 포트**로 안내 |
| **DMZ** | 공인 IP의 **모든 포트**를 → 내부의 **특정 사설 IP 주소**로 연결 |
| **슈퍼 DMZ** (Twin IP) | 공인 IP의 **모든 포트**를 → 내부의 **특정 MAC 주소**로 연결. 그 컴퓨터가 **공인 IP를 사용**하게 함 |

- 포트포워딩 예) 공인 IP `12.34.56.78` 의 **80 포트**로 접근 → 내부 `192.168.0.104:80` 으로

{: .시험 }
> 포트포워딩 = **특정 포트 → 특정 IP:포트** / DMZ = **모든 포트 → 특정 IP** / 슈퍼DMZ = **모든 포트 → 특정 MAC** (공인 IP 자체를 사용)

### 인터넷 공유기 설정 (IPTIME)

**공유기 접속**: 웹브라우저에 `192.168.0.1` 입력

**공인 IP 확인**: 로그인 화면, 기본설정 > 시스템 요약 정보 > 외부 IP 주소, `https://ko.ipshu.com/my_info`, 네이버/다음에서 "공인ip" 검색

| 설정 | 메뉴 |
|---|---|
| **포트포워딩** | 고급설정 > NAT/라우터 관리 > **포트포워드 설정** |
| **DMZ / Twin IP** | 고급설정 > NAT/라우터 관리 > **DMZ / Twin IP 설정** |
| **DDNS** | 고급설정 > 특수기능 > **DDNS 설정** (`iptime.org` 로 끝나는 도메인) |

**포트포워딩 예** (외부에서 TCP 80 → RPi 웹서버 80)

| 항목 | 값 |
|---|---|
| 규칙 이름 | 라즈베리파이 |
| 프로토콜 | **TCP** |
| 외부 포트 | 80 ~ 80 |
| 내부 IP 주소 | 라즈베리파이 IP |
| 내부 포트 | 80 |

### DDNS (dynamic domain name system)

| | 변환 |
|---|---|
| **DNS** | 도메인 이름 → **고정 IP** |
| **DDNS** | 도메인 이름 → **유동(동적) IP**. 유동 IP가 바뀌면 **실시간으로 DNS의 IP를 갱신** |

- 고정 IP를 할당받을 필요 없이, 개인이 **유동 IP로 DNS 기능**을 사용 가능

---

## [실습 1] 외부에서 Flask 웹서버로 LED 3개 제어

포트포워딩을 통해 **외부 IP로 Flask 웹서버에 접속**해 라즈베리파이를 제어

### 배선

준비물: **220Ω 저항 3개, LED 3개, 전선**

| 라즈베리파이 | LED |
|---|---|
| **GPIO 23** | 빨강 LED + 극 |
| **GPIO 24** | 노랑 LED + 극 |
| **GPIO 25** | 초록 LED + 극 |
| **GND** | 각 LED − 극 |

### 디렉토리 구성

```
ch11/
├── homeLED.py
└── templates/
    └── homeLED.html      ← view 렌더링 시 Flask가 호출
```

### 코드 (homeLED.py)

```python
# -*- coding: utf-8 -*-
import RPi.GPIO as GPIO
from flask import Flask, render_template, request

app = Flask(__name__)                    # Flask 웹서버 객체 생성

GPIO.setwarnings(False)                  # 불필요한 warning 제거
GPIO.setmode(GPIO.BCM)                   # GPIO 핀 번호 모드 설정

# dictionary형 변수 pins 를 생성하고 GPIO 23, 24, 25 핀 설정
pins = {
    23: {'name':'RED LED', 'state': GPIO.LOW},
    24: {'name':'Yellow LED', 'state': GPIO.LOW},
    25: {'name':'Green LED', 'state': GPIO.LOW}
}

# GPIO 23, 24, 25 핀을 출력으로 설정하고 0V(GPIO.LOW)로 초기화
for pin in pins:
    GPIO.setup(pin, GPIO.OUT)
    GPIO.output(pin, GPIO.LOW)

# 웹서버의 URL 주소로 접근하면 main 함수 실행
@app.route("/")
def main():
    for pin in pins:                                 # 핀의 현재 상태 업데이트
        pins[pin]['state'] = GPIO.input(pin)
    templateData = {'pins': pins}                    # 현재 상태를 포함하는 pins 저장
    return render_template('homeLED.html', **templateData)

# URL 끝에 "/GPIO핀번호/action" 을 붙여서 접근하면 action 값에 따라 동작
@app.route("/<changePin>/<action>")
def action(changePin, action):
    changePin = int(changePin)                       # URL 로 받은 핀 번호 (문자열 → 정수)
    deviceName = pins[changePin]['name']             # 핀에 설정된 LED 이름
    if action == 'on':
        GPIO.output(changePin, GPIO.HIGH)            # 3.3V
    if action == 'off':
        GPIO.output(changePin, GPIO.LOW)             # 0V
    pins[changePin]['state'] = GPIO.input(changePin) # 상태 업데이트
    templateData = {'pins': pins}
    return render_template('homeLED.html', **templateData)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=False)
```

{: .중요 }
> - URL 로 받은 값은 **항상 문자열** → `pins` 딕셔너리의 키(정수)로 쓰려면 **`int(changePin)`**
> - `render_template('homeLED.html', **templateData)` — `**` 는 딕셔너리를 **키워드 인자로 풀어서** 전달 → html 안에서 `pins` 라는 이름으로 사용
> - 출력 핀도 **`GPIO.input(pin)`** 으로 현재 상태(0/1)를 읽을 수 있다

### Jinja2 템플릿 문법

Jinja2 템플릿 엔진으로 html 문서 내에 **코드 조각을 삽입**하여 웹페이지를 **동적으로 생성**

| 문법 | 용도 |
|---|---|
| **`{% … %}`** | **조건문 / 반복문** (`for`, `if`, `else`, `endif`, `endfor`) |
| **`{{ … }}`** | **출력문** (변수 값 출력) |

### 코드 (templates/homeLED.html)

```html
<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
</head>
<body>
    <h1>웹서버 GPIO 제어</h1>
    {% for pin in pins %}
    <p>
        The {{ pins[pin].name }}
        {% if pins[pin].state == True %}
        is currently on (<a href="/{{pin}}/off">끄기</a>)
        {% else %}
        is currently off (<a href="/{{pin}}/on">켜기</a>)
        {% endif %}
    </p>
    {% endfor %}
</body>
</html>
```

### Jinja2 로 생성된 결과 HTML

```html
<h1>웹서버 GPIO 제어</h1>
<p>
    The RED LED
    is currently off (<a href="/23/on">켜기</a>)
</p>
<p>
    The Yellow LED
    is currently off (<a href="/24/on">켜기</a>)
</p>
<p>
    The Green LED
    is currently off (<a href="/25/on">켜기</a>)
</p>
```

{: .주의 }
> Jinja2 는 블록마다 **닫는 태그가 필수**: `{% for %}` … **`{% endfor %}`**, `{% if %}` … **`{% endif %}`**

### 포트포워딩 설정 (외부 → Flask 5000)

| 항목 | 값 |
|---|---|
| 규칙 이름 | 임의 (예: RPi Flask) |
| 프로토콜 | **TCP** |
| 외부 포트 | **5000 ~ 5000** |
| 내부 IP 주소 | 본인 라즈베리파이 IP (예: 192.168.0.40) |
| 내부 포트 | **5000** |

### 실행 / 접속

```bash
$ python homeLED.py          # 또는 python3 homeLED.py
```

- 외부 IP(예: `203.237.183.134:5000`) 또는 도메인 이름(예: `kjsung80.iptime.org:5000`)으로 접속

{: .참고 }
> Pi 에서: `~/final/02_flask_html/02_homeLED.py` (+ `templates/homeLED.html`, 아래 [실습 2] 의 버튼 버전)

---

## [실습 2] 버튼과 스타일을 넣은 homeLED.html

CSS 파일 대신 **`<style>` 태그**로 글자 크기, 정렬 등을 수정하고 버튼을 넣음. (homeLED.py 는 그대로)

### 코드 (templates/homeLED.html)

```html
<!DOCTYPE html>
<html lang='ko'>
<head>
    <meta charset="UTF-8">
    <title>GPIO TEST</title>
    <style>
        body {font-size:120%;}                                            <!--tag-->
        #main {display: table; margin: auto; padding: 0 10px 0 10px;}     <!--id-->
        .button {padding: 5px 5px 5px 5px; width: 100%; font-size: 120%;} <!--class-->
        #but1 {background-color: mistyrose;}                              <!--id-->
        #but2 {background-color: honeydew;}                               <!--id-->
    </style>
</head>
<body>
    <div id="main">
        <h2>웹서버 GPIO 제어</h2>
        {% for pin in pins %}
        <p>The {{ pins[pin].name }}
            {% if pins[pin].state == True %}
            <a href="/{{pin}}/off"><button id='but1'>끄기</button></a>
            {% else %}
            <a href="/{{pin}}/on"><button id='but2'>켜기</button></a>
            {% endif %}
        </p>
        {% endfor %}
    </div>
</body>
</html>
```

| 속성 | 의미 |
|---|---|
| **margin** | **바깥쪽** 여백 (상, 우, 하, 좌) |
| **padding** | **안쪽** 여백 (상, 우, 하, 좌) |

- `margin: 30px 10px 20px 50px` → 위 30px, 오른쪽 10px, 아래 20px, 왼쪽 50px (**시계 방향**)

{: .시험 }
> CSS 선택자: **`body`** = 태그, **`#main`** = id, **`.button`** = class

---

## 디버깅

### SSH 로 원격 접속 및 파일 전송

SSH (secure shell)
: 보안적으로 안전하게 네트워크상의 다른 컴퓨터에 **원격으로 접속**하고, 명령을 실행하고, 파일을 전송할 때 사용하는 프로토콜. **포트 번호 22번**.

- 터미널 에뮬레이터(putty, xshell)로 PC에서 RPi에 원격 접속
- **SFTP** (secure file transfer protocol) 로 PC ↔ RPi 파일 전송

**SSH 활성화**

- GUI: 시작 메뉴 > 기본 설정 > Raspberry Pi Configuration > **Interfaces** 에서 SSH **Enable** → 재부팅
- 터미널: `sudo raspi-config` → **3 Interface Options** → **SSH** → Yes → OK → Finish

### VSCode 원격 접속 (Remote - SSH)

1. VSCode **Extensions** 에서 `remote-ssh` 검색 → **Remote - SSH** 설치
2. 왼쪽 하단 **"open a remote window"** 아이콘 → **Remote-SSH: Connect to Host...**
3. `사용자이름@RPi_IP 또는 도메인` (예: `pi@192.168.0.5`) 입력 → **Linux** 선택 → 암호 입력
4. File > **Open Folder** 로 소스코드 디렉토리 선택
5. Terminal > **New Terminal** 로 하단에 터미널 생성

### VSCode 디버거

디버깅 (debugging)
: 작성한 프로그램이 의도대로 작동하지 않을 때 **에러의 원인을 찾아내는 과정**. 하버드대 Mark I 컴퓨터 진공관 사이의 **나방**으로 인한 오류를 "버그"라고 부른 데서 유래.

디버거 (debugger)
: 프로그래밍 오류를 찾기 위한 디버깅 도구 (GNU 유틸리티)

- 프로그램 실행 도중 지정된 **중단점(breakpoint)** 에서 멈춤 → 그 지점의 **변수나 콜 스택**을 조사
- 소스코드의 **줄(line) 단위**로 명령을 받아 디버깅

| 단축키 | 내용 |
|---|---|
| **F5** | 디버깅 실행 / **다음 breakpoint 로 이동** |
| **Ctrl + F5** | **디버깅 없이** 실행 |
| **Shift + F5** | 디버깅 종료 |
| Ctrl + Shift + F5 | 디버깅 재시작 |
| **F10** | **Step Over** (다음 줄로 이동) |
| **F11** | **Step Into** (함수 내로 이동) |
| **Shift + F11** | **Step Out** (함수에서 나옴) |

{: .시험 }
> **F10 = Step Over** (함수 안으로 안 들어감), **F11 = Step Into** (함수 안으로), **Shift+F11 = Step Out**
