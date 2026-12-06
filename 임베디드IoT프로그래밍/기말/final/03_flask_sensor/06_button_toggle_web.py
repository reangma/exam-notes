#-*-coding:utf-8-*-
# 기능: 버튼 누를 때마다 LED 토글(callback + global) + 웹에서 상태 확인/변경 (중간2 버튼 토글 + Flask 조합)
# 핀:   버튼 15 (pull-down)  LED 20
# URL:  /state  /led/on  /led/off  /count
# 키워드: 버튼 콜백 토글 global 웹 상태 LED add_event_detect 누른 횟수 count 조합
# 실행: ~/final/py 06_button_toggle_web.py   (종료 Ctrl+C)
# 메모: callback 은 백그라운드 스레드에서 돌고 app.run 은 메인에서 멈춰 있음 → 둘이 동시에 동작

from flask import Flask
import RPi.GPIO as GPIO

app = Flask(__name__)

button_pin = 15
LED = 20

GPIO.setwarnings(False)
GPIO.setmode(GPIO.BCM)
GPIO.setup(button_pin, GPIO.IN, pull_up_down=GPIO.PUD_DOWN)
GPIO.setup(LED, GPIO.OUT, initial=GPIO.LOW)

light_on = False        # 현재 LED 상태
count = 0               # 버튼 누른 횟수


def button_callback(channel):
    global light_on, count              # 바깥 변수를 바꾸려면 global 필수
    light_on = not light_on             # False <=> True
    count = count + 1
    GPIO.output(LED, light_on)          # True → 켜짐, False → 꺼짐
    print("button pushed:", count, "LED", "ON" if light_on else "OFF")


GPIO.add_event_detect(button_pin, GPIO.RISING, callback=button_callback, bouncetime=300)


@app.route("/state")
def state():
    if light_on:
        return "LED is ON"
    return "LED is OFF"


@app.route("/led/<action>")
def led(action):
    global light_on
    if action == "on":
        light_on = True
    elif action == "off":
        light_on = False
    else:
        return "error"
    GPIO.output(LED, light_on)
    return "LED " + action.upper()


@app.route("/count")
def get_count():
    return "Button pushed %d times" % count


if __name__ == "__main__":
    try:
        app.run(host="0.0.0.0")
    finally:
        GPIO.cleanup()
