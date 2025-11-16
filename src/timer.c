#include <stdint.h>

/* UT699 Timer registers - adjust addresses based on memory map */
#define TIMER_BASE_ADDR             0x80000300
#define TIMER_CONFIG_REG          (TIMER_BASE_ADDR + 0x08)
#define TIMER_1_SCALER_REG          (TIMER_BASE_ADDR + 0x00)
#define TIMER_1_SCALER_RELOAD_REG   (TIMER_BASE_ADDR + 0x04)
#define TIMER_1_COUNTER_REG         (TIMER_BASE_ADDR + 0x10)
#define TIMER_1_RELOAD_REG          (TIMER_BASE_ADDR + 0x14)
#define TIMER_1_CONTROL_REG         (TIMER_BASE_ADDR + 0x18)

/* Timer control register bits */
#define TIMER_ENABLE        (1 << 0)
#define TIMER_RELOAD_ENABLE (1 << 1)
#define TIMER_LOAD          (1 << 2)
#define TIMER_INT_ENABLE    (1 << 3)

/* System clock frequency - adjust for UT699 configuration */
#define SYSTEM_CLOCK_HZ     48000000  /* 66 MHz typical for UT699 */

static volatile uint64_t microsecond_counter = 0;

void timer_init(uint32_t quantum_ms) {
    uint32_t reload_value;
    //volatile uint32_t *timer_timtcr = (volatile uint32_t*)TIMER_CONFIG_REG;
    volatile uint32_t *timer_ctrl = (volatile uint32_t*)TIMER_1_CONTROL_REG;
    volatile uint32_t *timer_reload = (volatile uint32_t*)TIMER_1_RELOAD_REG;
    volatile uint32_t *timer_prescaler =
	(volatile uint32_t*)TIMER_1_SCALER_REG;
    volatile uint32_t *timer_prescaler_reload =
	(volatile uint32_t*)TIMER_1_SCALER_RELOAD_REG;

    *timer_prescaler = *timer_prescaler_reload = 47;
    
    /* Calculate reload value for desired quantum */
    reload_value = ((SYSTEM_CLOCK_HZ / 1000 / 48) * quantum_ms);
    
    /* Disable timer first */
    *timer_ctrl = 0;

    /* Set reload value */
    *timer_reload = reload_value;

    /* Load initial value */
    *timer_ctrl = TIMER_LOAD;

    /* Enable timer with interrupt and reload */
    //*timer_ctrl = TIMER_ENABLE | TIMER_RELOAD_ENABLE | TIMER_INT_ENABLE;
    *timer_ctrl = TIMER_ENABLE | TIMER_INT_ENABLE;
    microsecond_counter = 0;
}
