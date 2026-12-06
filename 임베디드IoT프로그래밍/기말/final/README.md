# 임베디드IoT프로그래밍 기말 코드 모음 (`~/final`)

시험 때는 라즈베리파이 터미널에서 이 폴더만 본다. 처음 열 파일은 `00_INDEX.py`.

```sh
cd ~/final
cat 00_INDEX.py | less       # 문제 키워드 → 파일 지도
head -n 6 */*.py             # 모든 파일의 기능/핀/URL/키워드
grep -rl "초음파" .           # 단어로 파일 찾기
~/final/py 파일.py            # 모든 모듈이 깔린 파이썬으로 실행
```

## 폴더

| 폴더 | 내용 |
|---|---|
| `01_flask_basic/` | Flask 라우팅: 고정, `<var>`, 쿼리스트링 |
| `02_flask_html/` | templates/static, fetch 버튼, Jinja for |
| `03_flask_sensor/` | 센서 + Flask: 버튼, PWM, 초음파, ADC, 대시보드, 토글, OLED |
| `04_mqtt/` | paho pub/sub, Flask↔NodeMCU, 버튼↔LED |
| `05_api/` | 기상청 초단기실황 API (T1H/WSD/REH) |
| `06_process_cron/` | 백그라운드 실행, ps/kill, cron/rc.local |
| `07_arduino/` | NodeMCU(ESP8266) 스케치: Blink, MQTT, 버튼, A0 |
| `10_sensor/` | 중간 범위 GPIO 센서 (LED, 버튼, PWM, 초음파, PIR, MCP3008, 조이스틱, OLED) |
| `20_past_exam/` | Lec7·Lec10 퀴즈, 중간고사 3문항 풀이 |
| `snippets.py` | 함수 조각 모음 (readadc, get_distance, oled_show, MQTT, thread …). 실행하지 않음 |

## 파일 머리말 규칙

모든 `.py` 는 첫 6줄이 같은 형식이라 `head -n 6` 으로 바로 고를 수 있다.

```
#-*-coding:utf-8-*-
# 기능: …
# 핀:   …
# URL:  …
# 키워드: …
# 실행: ~/final/py 파일명.py
```

`.ino` 는 `//` 주석에 URL 대신 `토픽`, 그리고 `업로드` 줄이 있다.

## 그 밖의 파일

- `py` — `~/OLED/.venv/bin/python` 을 부르는 실행 스크립트 (flask, paho, requests, RPi.GPIO, spidev, adafruit_ssd1306 모두 설치됨)
- `_put_key.sh` — Pi 에서만 실행. `~/10_quiz` 의 기상청 키를 `05_api/`, `20_past_exam/lec10_quiz/` 의 자리표시자에 채운다. 저장소에는 키가 없다.
- `_generate.py` — PC 에서 `python final/_generate.py` 로 정리 파일(`임베디드_기말_주요함수_정리.py`)의 예제를 01~06 폴더로 다시 만든다.
