<template>
  <div class="prime-time-card">
    <div class="card h-100">
      <div class="card-header" :class="headerClass">
        <h5 class="card-title mb-0">Prime Time {{ primeTime }}</h5>
        <small>{{ timeRange }}</small>
      </div>
      <div class="card-body">
        <div v-if="loading" class="text-center">
          <div class="spinner-border" role="status">
            <span class="visually-hidden">Chargement...</span>
          </div>
        </div>
        <div v-else>
          <div v-for="programme in programmes" :key="programme.start_time" class="programme-item mb-3">
            <div class="d-flex align-items-start">
              <img v-if="programme.icon_url" :src="programme.icon_url" :alt="programme.channel" class="channel-icon me-2">
              <div class="flex-grow-1">
                <h6 class="mb-1">{{ programme.title }}</h6>
                <img :src="programme.icon_url" class="prog-cover"/>
                <small class="text-muted d-block">{{ programme.channel }}</small>
                <small class="text-muted">
                  {{ formatTime(programme.start_time) }} - {{ formatTime(programme.stop_time) }}
                </small>
                <p class="mb-1 small">{{ programme.description }}</p>
                <span v-if="programme.category" class="badge bg-secondary me-1">{{ programme.category }}</span>
                <span v-if="programme.rating" class="badge bg-warning">{{ programme.rating }}</span>
              </div>
            </div>
          </div>
          <div v-if="programmes.length === 0" class="text-muted text-center">
            Aucun programme trouvé
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'ProgrammeList',
  props: {
    primeTime: Number,
    date: String,
    programmes: Array,
    loading: Boolean
  },
  computed: {
    headerClass() {
      return {
        'bg-primary': this.primeTime === 1,
        'bg-success': this.primeTime === 2,
        'bg-info': this.primeTime === 3
      }
    },
    timeRange() {
      const ranges = {
        1: '20h00 - 22h00',
        2: '22h00 - 00h00',
        3: '00h00 - 02h00'
      }
      return ranges[this.primeTime]
    }
  },
  methods: {
    formatTime(dateTime) {
      return new Date(dateTime).toLocaleTimeString('fr-FR', { 
        hour: '2-digit', 
        minute: '2-digit' 
      })
    }
  }
}
</script>

<style scoped>
.channel-icon {
  width: 30px;
  height: 30px;
  object-fit: contain;
}

.programme-item {
  padding: 10px;
  border-left: 3px solid #007bff;
  background-color: #f8f9fa;
  border-radius: 0 5px 5px 0;
}

.prime-time-card {
  margin-bottom: 20px;
}
</style>