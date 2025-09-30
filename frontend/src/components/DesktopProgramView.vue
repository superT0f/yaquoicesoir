<template>
  <div class="desktop-program-grid">
    <div class="row g-3">
      <div v-for="channel in filteredChannels" :key="channel.id" class="col-12">
        <div class="channel-section">
          <div class="channel-header d-flex align-items-center mb-2">
            <img :src="getChannelIcon(channel.id)" :alt="channel.name" 
                 class="channel-icon-lg me-3" :class="getExtraClassByChannelID(channel.id)">
            <h4 class="channel-title mb-0">{{ channel.name }}</h4>
          </div>

          <div class="prime-time-row">
            <div v-for="pt in 3" :key="pt" class="prime-time-slot">
              <div class="prime-time-header-desktop">
                <h5>{{ getPrimeTimeLabel(pt) }}</h5>
              </div>
              <div class="program-cards">
                <ProgramCard
                  v-for="programme in channelProgrammes(channel.id, pt)"
                  :key="programme.start_time + '_' + pt"
                  :programme="programme"
                  :is-mobile="false"
                />

                <NoProgram
                  v-if="channelProgrammes(channel.id, pt).length === 0"
                  :is-mobile="false"
                />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { getPrimeTimeLabel } from '../utils/primeTimeUtils';
import { getChannelIcon } from '../utils/imageUtils';
import { getExtraClassByChannelID } from '../utils/channelUtils';
import ProgramCard from './ProgramCard.vue';
import NoProgram from './NoProgram.vue';

export default {
  name: 'DesktopProgramView',
  components: {
    ProgramCard,
    NoProgram
  },
  props: {
    filteredChannels: Array,
    programmes: Array,
    getProgrammesForChannelAndPrimeTime: Function
  },
  methods: {
    getPrimeTimeLabel,
    getChannelIcon,
    getExtraClassByChannelID,
    
    channelProgrammes(channelId, primeTime) {
      return this.getProgrammesForChannelAndPrimeTime(channelId, primeTime);
    }
  }
};
</script>

<style scoped>
.desktop-program-grid {
  width: 100%;
}

.channel-section {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 20px;
  margin-bottom: 20px;
  border: 1px solid #e9ecef;
  transition: all 0.3s ease;
}

.channel-section:hover {
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.channel-header {
  padding-bottom: 15px;
  border-bottom: 2px solid #dee2e6;
}

.channel-icon-lg {
  width: 60px;
  height: 40px;
  object-fit: contain;
  border-radius: 6px;
}

.channel-icon-lg.background-dark {
  background-color: lightgray;
}

.channel-title {
  color: #2c3e50;
  font-weight: 600;
}

.prime-time-row {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 25px;
  margin-top: 20px;
}

.prime-time-slot {
  display: flex;
  flex-direction: column;
}

.prime-time-header-desktop {
  text-align: center;
  margin-bottom: 15px;
  padding: 10px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  border-radius: 8px;
}

.prime-time-header-desktop h5 {
  margin: 0;
  font-size: 0.9em;
  font-weight: 500;
}

.program-cards {
  min-height: 200px;
  display: flex;
  flex-direction: column;
  gap: 15px;
}

/* Animation for channel sections */
.channel-section {
  animation: slideInUp 0.4s ease-out;
}

@keyframes slideInUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* Stagger animation for program cards */
.program-card {
  animation: fadeIn 0.5s ease-out;
}

.program-card:nth-child(1) { animation-delay: 0.1s; }
.program-card:nth-child(2) { animation-delay: 0.2s; }
.program-card:nth-child(3) { animation-delay: 0.3s; }

@keyframes fadeIn {
  from {
    opacity: 0;
    transform: scale(0.95);
  }
  to {
    opacity: 1;
    transform: scale(1);
  }
}

/* Responsive adjustments for desktop */
@media (max-width: 1200px) {
  .prime-time-row {
    grid-template-columns: 1fr;
    gap: 20px;
  }
  
  .prime-time-slot {
    border: 1px solid #e9ecef;
    border-radius: 10px;
    padding: 15px;
    background: white;
  }
}

@media (max-width: 768px) {
  .channel-section {
    padding: 15px;
  }
  
  .channel-icon-lg {
    width: 50px;
    height: 35px;
  }
  
  .channel-title {
    font-size: 1.2em;
  }
}
</style>