<template>
  <div class="compact-header mb-4" v-show="showFilters">
    <div class="d-flex justify-content-between align-items-center">
      <div class="d-flex gap-2">
        <div class="date-picker">
          <!-- Fix: Use :value and @input instead of v-model -->
          <input 
            type="date" 
            :value="selectedDate" 
            @input="$emit('update:selected-date', $event.target.value)" 
            class="form-control form-control-sm"
          >
        </div>
        <div class="dropdown">
          <button class="btn btn-outline-primary btn-sm dropdown-toggle" type="button" 
                  @click="$emit('toggle-filters')" :aria-expanded="showFilters.toString()">
            <i class="bi bi-funnel"></i> Filtres
          </button>
          <div class="dropdown-menu dropdown-menu-end p-3 filters-dropdown" v-show="showFilters">
            <ChannelFilter
              :channels="channels"
              :selected-channels="selectedChannels"
              @select-all="selectAllChannels"
              @deselect-all="deselectAllChannels"
              @select-popular="selectPopularChannels"
              @update:selected-channels="$emit('update:selected-channels', $event)"
              @apply-filters="$emit('apply-filters')"
              @reset-filters="$emit('reset-filters')"
            />
          </div>
        </div>
      </div>
    </div>
    <p class="text-muted mb-0 mt-2">Programmes du {{ formatDisplayDate(selectedDate) }}</p>
  </div>
</template>

<script>
import { formatDisplayDate } from '../utils/dateUtils';
import ChannelFilter from './ChannelFilter.vue';

export default {
  name: 'DesktopHeader',
  components: {
    ChannelFilter
  },
  props: {
    selectedDate: String,
    showFilters: Boolean,
    channels: Array,
    selectedChannels: Array
  },
  emits: [
    'toggle-filters',
    'update:selected-date', // Add this
    'update:selected-channels',
    'apply-filters',
    'reset-filters'
  ],
  methods: {
    formatDisplayDate,
    selectAllChannels() {
      this.$emit('update:selected-channels', this.channels.map(channel => channel.id));
    },
    deselectAllChannels() {
      this.$emit('update:selected-channels', []);
    },
    selectPopularChannels() {
      this.$emit('update:selected-channels', 
        this.channels.filter(channel => channel.popular).map(channel => channel.id)
      );
    }
  }
};
</script>

<style scoped>
.compact-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 20px;
  border-radius: 12px;
  margin: -20px -20px 20px -20px;
}

.filters-dropdown {
  min-width: 350px;
}
</style>