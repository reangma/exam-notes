// 기능: NodeMCU 버튼 누르면 button 토픽에 "pressed" publish → RPi LED 토글 — mqtt_esp8266 변형
// 핀:   버튼 D1 ─ GND (INPUT_PULLUP)
// 토픽: 게시 button                 (RPi 쪽: 04_mqtt/06_mqtt_sub_led.py  또는 mosquitto_sub -t button)
// 키워드: 아두이노 NodeMCU MQTT 버튼 publish digitalRead INPUT_PULLUP pressed RPi LED 제어
// 업로드: Tools > Board > NodeMCU 1.0 (ESP-12E Module), Tools > Port > COM#, → 버튼
// 바꿀 곳: ssid, password, mqtt_server

#include <ESP8266WiFi.h>
#include <PubSubClient.h>

const char* ssid = "100685_HOTSPOT";
const char* password = "ad123456789!";
const char* mqtt_server = "192.168.137.76";

int button_pin = D1;
int last_state = HIGH;

WiFiClient espClient;
PubSubClient client(espClient);

void setup_wifi() {
  delay(10);
  Serial.print("Connecting to ");
  Serial.println(ssid);
  WiFi.mode(WIFI_STA);
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("");
  Serial.println("WiFi connected");
}

void reconnect() {
  while (!client.connected()) {
    Serial.print("Attempting MQTT connection...");
    String clientId = "ESP8266Client-";
    clientId += String(random(0xffff), HEX);
    if (client.connect(clientId.c_str())) {
      Serial.println("connected");
    } else {
      Serial.print("failed, rc=");
      Serial.println(client.state());
      delay(5000);
    }
  }
}

void setup() {
  pinMode(button_pin, INPUT_PULLUP);
  Serial.begin(115200);
  setup_wifi();
  client.setServer(mqtt_server, 1883);
}

void loop() {
  if (!client.connected()) {
    reconnect();
  }
  client.loop();

  int now_state = digitalRead(button_pin);
  if (last_state == HIGH && now_state == LOW) {   // 누른 순간
    client.publish("button", "pressed");
    Serial.println("Publish button: pressed");
    delay(200);                                    // 채터링 무시
  }
  last_state = now_state;
  delay(10);
}
