#-*-coding:utf-8-*-
# 기능: 조이스틱 값을 터미널과 OLED 에 출력
# 핀:   MCP3008(SW CH0 Y CH1 X CH2) + OLED I2C(SDA SCL, 0x3C)
# URL:  -
# 키워드: OLED SSD1306 I2C 화면 출력 draw.text 조이스틱 PIL Image
# 실행: ~/final/py 13_oled_joystick.py   (종료 Ctrl+C)
# (원본: ~/docs/Lec6_GPIO_Sensors/OLED_MCP3008_joystick.py)

# =====================================================================
# [OLED_MCP3008_joystick.py] 조이스틱 값을 읽어서 터미널과 OLED 화면에 함께 출력
#
# 핵심 개념
#  - 통신 2개를 동시에 사용
#      MCP3008(조이스틱 값 읽기) ↔ SPI 통신   (Joystick.py와 같은 부분)
#      SSD1306 OLED(화면 출력)    ↔ I2C 통신   (SDA, SCL 두 선, 주소 0x3C)
#  - OLED에 그리는 순서 (PIL 라이브러리 사용)
#      1) Image.new()로 "메모리 속 빈 그림판"을 만듦 (화면 크기 128x64, 흑백 '1' 모드)
#      2) draw.text() / draw.rectangle()로 그림판에 그림   → 아직 화면에는 안 보임
#      3) display.image(image)로 그림판을 OLED에 넘기고, display.show()로 실제 화면에 표시
#  - 색: 0 = 검정(꺼짐), 255 = 흰색(켜짐)
#  - 글자 한 줄 높이가 8픽셀이라 y, y+8, y+16 으로 3줄을 씀
#  - 가상 환경(.venv)에 adafruit-circuitpython-ssd1306, spidev, pillow 설치 후 실행
#    (terminal_commands.sh의 OLED 부분 참고)
# =====================================================================

# 필요한 라이브러리를 불러옴
import time
import spidev
import adafruit_ssd1306
from PIL import Image, ImageDraw, ImageFont
from board import SCL, SDA
import busio

# adcnum번 채널의 아날로그 전압을 0~1023 디지털 값으로 읽어 옴 (설명은 MCP_3008.py 참고)
def readadc(adcnum):
    if adcnum > 7 or adcnum < 0:
        return -1

    r = spi.xfer2([1, (8+adcnum) << 4, 0])
    data = ((r[1] & 3) << 8) + r[2]
    return data

# MCP3008 채널 설정
sw_channel = 0
vrx_channel = 2
vry_channel = 1

spi = spidev.SpiDev()
spi.open(0,0)
spi.max_speed_hz = 100000


# I2C interface 생성
i2c = busio.I2C(SCL, SDA)

# 해상도가 128 X 64 픽셀인 SSD1306 OLED class의 인스턴스 display 생성(addr = 연결된 OLED 주소)
display = adafruit_ssd1306.SSD1306_I2C(128, 64, i2c)
#display = adafruit_ssd1306.SSD1306_I2C(128, 32, i2c, addr=0x3C)

# OLED 화면 초기화
display.fill(0)
# 갱신된 픽셀들로 구성된 OLED 화면 보여줌
display.show()

# OLED 화면에 출력할 직사각형과 문자열의 left top corner 위치(x,y) 설정
x = 0
padding = -2
y = padding

# OLED 화면에 출력할 문자열의 폰트 설정
font = ImageFont.load_default()

# 주워진 mode('1';흑백화면)과 크기(width,height)를 가지고 이미지 생성
width = display.width
height = display.height
image = Image.new('1', (width, height))

# 이미지 상에 그리기를 수행할 object 생성
draw = ImageDraw.Draw(image)

# 이미지상에 직사각형 그리기[위치와 크기, 윤곽선색(outline), 채우기색(fill) 설정]
# → 화면 전체를 검정으로 칠함 = 그림판 지우기
draw.rectangle((0,0,width,height), outline=0, fill=0) # 0: 검정색, 255: 흰색

while True:
    # 스위치, X, Y 축 포지션에 따른 디지털 전압값을 읽어 옴
    sw_val = readadc(sw_channel)
    vrx_pos = readadc(vrx_channel)
    vry_pos = readadc(vry_channel)

    # 측정값을 모니터 화면에 출력
    print('Switch = {0:0.2f}'.format(sw_val))
    print('X-axis = {0:0.2f}'.format(vrx_pos))
    print('Y-axis = {0:0.2f}'.format(vry_pos))

    # 매번 그림판을 지우고(검정) 새로 그림 → 이전 숫자와 안 겹침
    draw.rectangle((0,0,width,height), outline=0, fill=0)

    draw.text((x,y),   ' Switch = {0:0.2f}'.format(sw_val), font=font, fill=255)
    draw.text((x,y+8), ' X-axis = {0:0.2f}'.format(vrx_pos),font=font, fill=255)
    draw.text((x,y+16),' Y-axis = {0:0.2f}'.format(vry_pos), font=font, fill=255)

    # 갱신된 픽셀들로 구성된 OLED 화면 보여줌 (그림판 → OLED로 전송 → 표시)
    display.image(image)
    display.show()

    # 딜레이 시간 0.5초
    time.sleep(0.5)
