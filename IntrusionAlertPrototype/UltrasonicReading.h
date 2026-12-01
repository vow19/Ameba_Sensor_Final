#pragma once
#include <stdint.h>

// 與課堂接線一致；數字是板上 GPIO 標示，不是由上往下數的孔位。
namespace UltrasonicConfig {
constexpr int TRIG_PIN = 2;
constexpr int ECHO_PIN = 1;
constexpr uint32_t PERIOD_MS = 250;
constexpr uint32_t TIMEOUT_US = 30000;
constexpr uint32_t STALE_MS = 1500;
constexpr float MIN_CM = 2.0f;
constexpr float MAX_CM = 400.0f;
}

struct UltrasonicReading {
    uint32_t sequence = 0;
    uint32_t sampledMs = 0;
    uint32_t echoUs = 0;
    float cm = 0.0f;
    bool valid = false;

    void accept(uint32_t pulseUs, uint32_t now) {
        ++sequence;
        sampledMs = now;
        echoUs = pulseUs;
        cm = pulseUs * 0.0343f / 2.0f;
        valid = pulseUs != 0 && cm >= UltrasonicConfig::MIN_CM && cm <= UltrasonicConfig::MAX_CM;
    }
    bool fresh(uint32_t now) const {
        return sequence != 0 && uint32_t(now - sampledMs) <= UltrasonicConfig::STALE_MS;
    }
    const char *state(uint32_t now) const {
        if (!sequence) return "WAITING";
        if (!fresh(now)) return "STALE";
        if (!echoUs) return "NO_ECHO";
        return valid ? "OK" : "OUT_OF_RANGE";
    }
};
