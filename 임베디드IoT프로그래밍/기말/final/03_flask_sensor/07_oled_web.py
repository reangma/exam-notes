#-*-coding:utf-8-*-
# 기능: 웹으로 보낸 글자를 OLED 에 표시 + 센서 값을 1초마다 OLED 에 갱신하는 스레드 (OLED + Flask 조합)
# 핀:   OLED I2C (SDA=GPIO2, SCL=GPIO3, 0x3C)  LDR=MCP3008 CH0
# URL:  /oled/<msg>  /oled?msg=hello  /ldr
# 키워드: OLED 웹 메시지 표시 flask 스레드 threading 동시 실행 센서 갱신 LDR 조합 쿼리스트링
# 실행: ~/final/py 07_oled_web.py   (종료 Ctrl+C)
# 메모: while True 루프와 app.run 을 같이 쓰려면 루프를 threading.Thread(daemon=True) 로 돌린다

import time
import threading
from flask import Flask, request
import spidev
import adafruit_ssd1306
import busio
from board import SCL, SDA
from PIL import Image, ImageDraw, ImageFont

app = Flask(__name__)

# ---- MCP3008 ----
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000


def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    return ((r[1] & 3) << 8) + r[2]


# ---- OLED ----
i2c = busio.I2C(SCL, SDA)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
display.fill(0)
display.show()
width = display.width
height = display.height
image = Image.new('1', (width, height))
draw = ImageDraw.Draw(image)
font = ImageFont.load_default()
lock = threading.Lock()          # 웹 요청과 스레드가 동시에 OLED 를 그리지 않게


def oled_show(*lines):
    with lock:
        draw.rectangle((0, 0, width, height), outline=0, fill=0)
        y = -2
        for line in lines:
            draw.text((0, y), str(line), font=font, fill=255)
            y += 8
        display.image(image)
        display.show()


message = "Hello"                # 웹에서 바꾸는 글자


def sensor_loop():               # 1초마다 OLED 갱신 (백그라운드)
    while True:
        value = readadc(0)
        oled_show("MSG: " + message, "LDR: %d" % value, time.strftime("%H:%M:%S"))
        time.sleep(1)


@app.route("/oled/<msg>")
def oled_path(msg):
    global message
    message = msg
    return "OLED <- " + msg


@app.route("/oled")
def oled_query():
    global message
    message = request.args.get("msg", "no message")
    return "OLED <- " + message


@app.route("/ldr")
def ldr():
    return "LDR Value: %d" % readadc(0)


if __name__ == "__main__":
    threading.Thread(target=sensor_loop, daemon=True).start()   # 루프는 스레드로
    try:
        app.run(host="0.0.0.0")                                   # Flask 는 메인에서
    finally:
        display.fill(0)
        display.show()
        spi.close()
