#-*-coding:utf-8-*-
# 기능: & 로 백그라운드 실행 → ps / netstat / kill 연습용 Flask
# 핀:   LED 4
# URL:  /led/<state>
# 키워드: 프로세스 백그라운드 & ps kill netstat 포트 5000
# 실행: ~/final/py 01_process.py   (종료 Ctrl+C)
# 메모: ~/final/py 01_process.py &   →  ps -ef | grep process  →  kill PID
# (정리 파일의 ex_process 에서 자동 생성)

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

LED = 4
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/led/<state>")
def led(state):
    if (state == "on"):
        GPIO.output(LED, GPIO.HIGH)
        return "LED ON"
    elif (state == "off"):
        GPIO.output(LED, GPIO.LOW)
        return "LED OFF"
    else:
        return "error"

app.run(host="0.0.0.0")
