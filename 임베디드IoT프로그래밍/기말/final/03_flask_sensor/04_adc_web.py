#-*-coding:utf-8-*-
# 기능: MCP3008 채널 값을 웹으로 (가변저항/LDR/조이스틱 아무거나)
# 핀:   MCP3008 SPI CE0
# URL:  /adc/<ch>  예) /adc/0
# 키워드: MCP3008 ADC readadc spidev 가변저항 아날로그 전압 채널 웹
# 실행: ~/final/py 04_adc_web.py   (종료 Ctrl+C)
# (정리 파일의 ex_v5_adc 에서 자동 생성)

from flask import Flask
import spidev

app = Flask(__name__)
spi = spidev.SpiDev()
spi.open(0, 0)
spi.max_speed_hz = 100000

def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1
    r = spi.xfer2([1, (8 + adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

@app.route("/adc/<ch>")
def adc(ch):
    value = readadc(int(ch))
    if value == -1:
        return "channel must be 0~7"
    return "CH{} Value: {} ({:.2f} V)".format(ch, value, value * 3.3 / 1023)

app.run(host="0.0.0.0")
