<template>
  <div class="mobile-prime-time-view">
    <!-- <div class="prime-time-header">
      <h4>{{ getPrimeTimeLabel(currentPrimeTime) }}</h4>
    </div> -->
    
    <!-- Remove scrolling restrictions -->
    <div class="channels-container">
      <div v-for="channel in filteredChannels" :key="channel.id" 
           class="channel-program-mobile">
        <div class="channel-header-mobile">
          <img :src="getChannelIcon(channel.id)" :alt="channel.name" 
               class="channel-icon-mobile" :class="getExtraClassByChannelID(channel.id)">
          <!-- <span class="channel-name-mobile">{{ channel.name }}</span> -->
        </div>
        
        <div class="programs-container-mobile">
          <ProgramCard
            v-for="programme in channelProgrammes(channel.id)"
            :key="programme.start_time"
            :programme="programme"
            :is-mobile="true"
          />

          <NoProgram
            v-if="channelProgrammes(channel.id).length === 0"
            :is-mobile="true"
          />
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
  name: 'MobileProgramView',
  components: {
    ProgramCard,
    NoProgram
  },
  props: {
    currentPrimeTime: Number,
    filteredChannels: Array,
    programmes: Array,
    getProgrammesForChannelAndPrimeTime: Function
  },
  methods: {
    getPrimeTimeLabel,
    getChannelIcon,
    getExtraClassByChannelID,
    
    channelProgrammes(channelId) {
      return this.getProgrammesForChannelAndPrimeTime(channelId, this.currentPrimeTime);
    }
  }
};
</script>

<style scoped>
.mobile-prime-time-view {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-height: 0;
  height: 100%;
}

.prime-time-header {
  text-align: center;
  margin-bottom: 15px;
  padding: 15px;
  background: #f8f9fa;
  border-radius: 10px;
  flex-shrink: 0;
}

.prime-time-header h4 {
  margin: 0;
  color: #333;
  font-size: 1.1em;
}

/* Remove overflow since BetterScroll handles it */
.channels-container {
  flex: 1;
  padding-bottom: 10px;
  height: auto;
  min-height: 0;
}

.channel-program-mobile {
  background: #f8f9fa;
  border-radius: 12px;
  padding: 15px;
  margin-bottom: 15px;
}

.channel-header-mobile {
  display: flex;
  align-items: center;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 2px solid #dee2e6;
}

.channel-icon-mobile {
  width: 40px;
  height: 25px;
  object-fit: contain;
  margin-right: 10px;
}

.channel-icon-mobile.background-dark {
  background-color: lightgray;
  border-radius: 4px;
}

.channel-name-mobile {
  font-weight: bold;
  color: #333;
  font-size: 1.1em;
}

.programs-container-mobile {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.channel-program-mobile {
  animation: fadeInUp 0.3s ease-out;
}

@keyframes fadeInUp {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@media (max-width: 480px) {
  .channel-program-mobile {
    padding: 12px;
  }
  
  .prime-time-header {
    padding: 12px;
  }
  
  .prime-time-header h4 {
    font-size: 1em;
  }
  
  .channel-name-mobile {
    font-size: 1em;
  }
}
</style>