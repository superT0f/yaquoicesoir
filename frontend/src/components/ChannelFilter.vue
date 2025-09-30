<template>
  <div class="channel-filter">
    <h6 class="dropdown-header">🎬 Sélection des chaînes</h6>

    <div class="d-flex flex-wrap gap-2 mb-3">
      <button @click="$emit('select-all')" class="btn btn-sm btn-outline-primary">
        Toutes
      </button>
      <button @click="$emit('deselect-all')" class="btn btn-sm btn-outline-secondary">
        Aucune
      </button>
      <button @click="$emit('select-popular')" class="btn btn-sm btn-outline-success">
        Populaires
      </button>
    </div>

    <div class="channels-grid mb-3">
      <div v-for="channel in channels" :key="channel.id" class="channel-checkbox">
        <input type="checkbox" :id="'channel-' + channel.id" v-model="localSelectedChannels" :value="channel.id"
          class="btn-check">
        <label :for="'channel-' + channel.id" class="btn btn-outline-primary d-flex align-items-center channel-label"
          :class="{ 'active': localSelectedChannels.includes(channel.id) }">
          <img :src="getChannelIcon(channel.id)" :alt="channel.name" class="channel-icon"
            :class="getExtraClassByChannelID(channel.id)">
          <span class="channel-name ms-2">{{ channel.name }}</span>
        </label>
      </div>
    </div>

    <div class="d-grid gap-2">
      <button @click="$emit('apply-filters')" class="btn btn-success btn-sm">
        <i class="bi bi-arrow-clockwise"></i> Actualiser
      </button>
      <button @click="$emit('reset-filters')" class="btn btn-outline-secondary btn-sm">
        <i class="bi bi-arrow-counterclockwise"></i> Réinitialiser
      </button>
    </div>
  </div>
</template>

<script>
import { getExtraClassByChannelID } from '../utils/channelUtils';
import { getChannelIcon } from '../utils/imageUtils';

export default {
  name: 'ChannelFilter',
  props: {
    channels: Array,
    selectedChannels: Array
  },
  emits: [
    'select-all',
    'deselect-all',
    'select-popular',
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
    getExtraClassByChannelID
  }
};
</script>

<style scoped>
.channels-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
  gap: 8px;
  max-height: 300px;
  overflow-y: auto;
}

.channel-checkbox input {
  display: none;
}

.channel-label {
  width: 100%;
  text-align: left;
  transition: all 0.3s ease;
  padding: 8px;
  border-radius: 8px;
}

.channel-label:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
}

.channel-label.active {
  background-color: #0d6efd;
  color: white;
  border-color: #0d6efd;
}

.channel-icon {
  width: 24px;
  height: 24px;
  object-fit: contain;
}

.channel-icon.background-dark {
  background-color: lightgray;
  border-radius: 4px;
}

.channel-name {
  font-size: 0.9em;
  font-weight: 500;
}
</style>