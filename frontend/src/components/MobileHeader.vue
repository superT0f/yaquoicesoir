<template>
  <div class="mobile-header">
    <div class="header-content">
      <div class="date-section">
        <!-- Fix: Use :value and @input instead of v-model -->
        <input 
          type="date" 
          :value="selectedDate" 
          @input="$emit('update:selected-date', $event.target.value)" 
          class="form-control form-control-sm date-input"
        >
        <button class="btn btn-sm btn-outline-primary filters-btn" @click="$emit('toggle-filters')">
          <i class="bi bi-funnel"></i>
        </button>
      </div>
      <p class="date-display">{{ formatDisplayDate(selectedDate) }}</p>
      
      <div class="prime-time-switcher">
        <button class="nav-btn" @click="$emit('previous-prime-time')" :disabled="currentPrimeTime === 1">
          ←
        </button>
        <div class="prime-time-indicators">
          <span v-for="pt in 3" :key="pt" 
                class="indicator" 
                :class="{ active: currentPrimeTime === pt }"
                @click="$emit('prime-time-change', pt)">
            {{ getPrimeTimeLabel(pt) }}
          </span>
        </div>
        <button class="nav-btn" @click="$emit('next-prime-time')" :disabled="currentPrimeTime === 3">
          →
        </button>
      </div>
    </div>
  </div>
</template>

<script>
import { formatDisplayDate } from '../utils/dateUtils';
import { getPrimeTimeLabel } from '../utils/primeTimeUtils';

export default {
  name: 'MobileHeader',
  props: {
    selectedDate: String,
    currentPrimeTime: Number
  },
  emits: [
    'toggle-filters', 
    'previous-prime-time', 
    'next-prime-time', 
    'prime-time-change',
    'update:selected-date' // Add this
  ],
  methods: {
    formatDisplayDate,
    getPrimeTimeLabel
  }
};
</script>

<style scoped>
.mobile-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 15px;
  border-radius: 12px;
  margin: -20px -20px 0 -20px;
  flex-shrink: 0;
}

.header-content {
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.date-section {
  display: flex;
  gap: 10px;
  align-items: center;
}

.date-input {
  flex: 1;
  border: none;
  border-radius: 8px;
  padding: 8px 12px;
}

.filters-btn {
  border: 1px solid rgba(255, 255, 255, 0.5);
  color: white;
  padding: 8px 12px;
  background-color: transparent;
}

.date-display {
  margin: 0;
  font-size: 0.9em;
  opacity: 0.9;
  text-align: center;
}

.prime-time-switcher {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  padding: 0px;
}

.nav-btn {
  background: rgba(255, 255, 255, 0.2);
  border: none;
  color: white;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 1.2em;
}

.nav-btn:disabled {
  opacity: 0.3;
}

.prime-time-indicators {
  display: flex;
  gap: 15px;
}

.indicator {
  padding: 6px 12px;
  border-radius: 20px;
  background: rgba(255, 255, 255, 0.1);
  color: white;
  font-size: 0.8em;
  cursor: pointer;
  transition: all 0.3s ease;
  border: 3px solid transparent;
}

.indicator.active {
  background: rgba(255, 255, 255, 0.3);
  font-weight: bold;
  border: 3px solid #764ba2;
}
</style>