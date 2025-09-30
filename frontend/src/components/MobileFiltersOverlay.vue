<template>
  <div class="mobile-filters-overlay">
    <div class="mobile-filters-content">
      <div class="filters-header">
        <h5>Filtres</h5>
        <button class="close-btn" @click="$emit('close')">×</button>
      </div>
      
      <div class="channel-selection">
        <h6>Chaînes</h6>
        <div class="channel-buttons">
          <button @click="selectAllChannels" class="btn btn-sm btn-outline-primary">
            Toutes
          </button>
          <button @click="deselectAllChannels" class="btn btn-sm btn-outline-secondary">
            Aucune
          </button>
          <button @click="selectPopularChannels" class="btn btn-sm btn-outline-success">
            Populaires
          </button>
        </div>
        
        <div class="channels-list">
          <div v-for="channel in channels" :key="channel.id" class="channel-item">
            <input type="checkbox" :id="'mobile-channel-' + channel.id" 
                   v-model="localSelectedChannels" :value="channel.id" class="channel-check">
            <label :for="'mobile-channel-' + channel.id" class="channel-label-mobile">
              <img :src="getChannelIcon(channel.id)" :alt="channel.name"
                   class="channel-icon" :class="getExtraClassByChannelID(channel.id)">
              <span>{{ channel.name }}</span>
            </label>
          </div>
        </div>
      </div>
      
      <div class="filters-actions">
        <button @click="applyFilters" class="btn btn-success btn-block">
          Appliquer
        </button>
        <button @click="resetFilters" class="btn btn-outline-secondary btn-block">
          Réinitialiser
        </button>
      </div>
    </div>
  </div>
</template>

<script>
import { getChannelIcon } from '../utils/imageUtils';
import { getExtraClassByChannelID } from '../utils/channelUtils';

export default {
  name: 'MobileFiltersOverlay',
  props: {
    channels: Array,
    selectedChannels: Array
  },
  emits: [
    'close',
    'update:selected-channels',
    'apply-filters',
    'reset-filters'
  ],
  data() {
    return {
      localSelectedChannels: [...this.selectedChannels]
    };
  },
  watch: {
    localSelectedChannels(newVal) {
      this.$emit('update:selected-channels', newVal);
    },
    selectedChannels(newVal) {
      this.localSelectedChannels = [...newVal];
    }
  },
  methods: {
    getChannelIcon,
    getExtraClassByChannelID,
    
    selectAllChannels() {
      this.localSelectedChannels = this.channels.map(channel => channel.id);
    },
    
    deselectAllChannels() {
      this.localSelectedChannels = [];
    },
    
    selectPopularChannels() {
      this.localSelectedChannels = this.channels
        .filter(channel => channel.popular)
        .map(channel => channel.id);
    },
    
    applyFilters() {
      this.$emit('apply-filters');
      this.$emit('close');
    },
    
    resetFilters() {
      this.$emit('reset-filters');
      this.$emit('close');
    }
  }
};
</script>

<style scoped>
.mobile-filters-overlay {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.8);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 20px;
}

.mobile-filters-content {
  background: white;
  border-radius: 15px;
  padding: 20px;
  max-width: 400px;
  width: 100%;
  max-height: 80vh;
  overflow-y: auto;
}

.filters-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  border-bottom: 1px solid #eee;
  padding-bottom: 10px;
}

.filters-header h5 {
  margin: 0;
  color: #333;
}

.close-btn {
  background: none;
  border: none;
  font-size: 1.5em;
  color: #666;
  cursor: pointer;
}

.channel-selection h6 {
  margin-bottom: 15px;
  color: #333;
}

.channel-buttons {
  display: flex;
  gap: 8px;
  margin-bottom: 15px;
}

.channel-buttons .btn {
  flex: 1;
  font-size: 0.8em;
}

.channels-list {
  max-height: 200px;
  overflow-y: auto;
  margin-bottom: 20px;
}

.channel-item {
  display: flex;
  align-items: center;
  padding: 8px 0;
  border-bottom: 1px solid #f0f0f0;
}

.channel-check {
  margin-right: 10px;
}
.mobile-filters-overlay button {
  border-radius: 5px;
  
}
.channel-label-mobile {
  display: flex;
  align-items: center;
  flex: 1;
  cursor: pointer;
  padding: 8px;
  border-radius: 8px;
  transition: background-color 0.2s ease;
}

.channel-label-mobile:hover {
  background-color: #f8f9fa;
}

.channel-label-mobile .channel-icon {
  width: 24px;
  height: 24px;
  object-fit: contain;
  margin-right: 10px;
}

.channel-label-mobile span {
  font-size: 0.9em;
  font-weight: 500;
}

.filters-actions {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.btn-block {
  width: 100%;
}

@media (max-width: 480px) {
  .mobile-filters-overlay {
    padding: 10px;
  }
  
  .mobile-filters-content {
    padding: 15px;
  }
  
  .channel-buttons {
    flex-direction: column;
  }
}
</style>