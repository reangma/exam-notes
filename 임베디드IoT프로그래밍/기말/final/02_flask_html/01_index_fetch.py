#-*-coding:utf-8-*-
# 기능: HTML 버튼 2개 → fetch('/led/on') → 결과를 #result 에 표시
# 핀:   LED 4
# URL:  /  /led/on  /led/off
# 키워드: HTML 버튼 fetch render_template templates static css 웹페이지 index.html 자바스크립트
# 실행: ~/final/py 01_index_fetch.py   (종료 Ctrl+C)   템플릿: index.html, style.css
# (정리 파일의 ex_index_fetch 에서 자동 생성)

from flask import Flask, request
from flask import render_template
import RPi.GPIO as GPIO

LED = 4
app = Flask(__name__)
GPIO.setmode(GPIO.BCM)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/led/on")
def led_on():
    try:
        GPIO.output(LED, GPIO.HIGH)
        return "ok"
    except Exception:                 # 강의: except expression as identifier:
        return "fail"

@app.route("/led/off")
def led_off():
    try:
        GPIO.output(LED, GPIO.LOW)
        return "ok"
    except Exception:
        return "fail"

app.run(host="0.0.0.0")
