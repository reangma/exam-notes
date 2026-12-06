// 기능: LED 2초 켜고 1초 끄기 반복 (강의: 예제 > 01.Basics > Blink 수정)
// 핀:   D0 ─ 220Ω ─ LED(+), LED(-) ─ GND
// 토픽: -
// 키워드: 아두이노 NodeMCU blink LED 깜빡 pinMode digitalWrite delay setup loop
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// (정리 파일의 NODEMCU_* 에서 자동 생성)

int led_pin = D0;                 // NodeMCU 의 디지털 핀 D0 에 LED 연결

void setup() {
  pinMode(led_pin, OUTPUT);       // D0 를 출력으로 설정
}

void loop() {
  digitalWrite(led_pin, HIGH);    // LED 켜기
  delay(2000);                    // 2초 대기 (ms 단위)
  digitalWrite(led_pin, LOW);     // LED 끄기
  delay(1000);                    // 1초 대기
}
