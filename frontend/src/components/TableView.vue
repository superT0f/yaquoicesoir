<template>
    <div class="table-view">
        <!-- Mobile Header -->
        <MobileHeader v-if="isMobile" :selected-date="selectedDate" :current-prime-time="currentPrimeTime"
            @toggle-filters="showFilters = true" @previous-prime-time="previousPrimeTime"
            @next-prime-time="nextPrimeTime" @prime-time-change="currentPrimeTime = $event"
            @update:selected-date="selectedDate = $event" />

        <!-- Desktop Header -->
        <DesktopHeader v-else :selected-date="selectedDate" :show-filters="showFilters" :channels="channels"
            :selected-channels="selectedChannels" @toggle-filters="toggleFilters"
            @update:selected-channels="selectedChannels = $event" @apply-filters="applyFilters"
            @reset-filters="resetFilters" @update:selected-date="selectedDate = $event" />

        <!-- Mobile Filters Overlay -->
        <MobileFiltersOverlay v-if="isMobile && showFilters" :channels="channels" :selected-channels="selectedChannels"
            @close="showFilters = false" @update:selected-channels="selectedChannels = $event"
            @apply-filters="applyFilters" @reset-filters="resetFilters" />

        <!-- Loading State -->
        <LoadingState v-if="loading" />

        <!-- Program Grid with BetterScroll -->
        <div v-else class="program-grid" :class="{ 'program-grid-mobile': isMobile }">

            <!-- Scroll Container for Mobile -->
            <div v-if="isMobile" class="scroll-wrapper" ref="scrollWrapper">
                <div class="scroll-content">
                    <!-- Mobile View -->
                    <MobileProgramView :current-prime-time="currentPrimeTime" :filtered-channels="filteredChannels"
                        :programmes="programmes"
                        :get-programmes-for-channel-and-prime-time="getProgrammesForChannelAndPrimeTime" />
                </div>
            </div>

            <!-- Desktop View (no scroll wrapper) -->
            <DesktopProgramView v-else :filtered-channels="filteredChannels" :programmes="programmes"
                :get-programmes-for-channel-and-prime-time="getProgrammesForChannelAndPrimeTime" />
        </div>
    </div>
</template>

<script>
import { ref, computed, watch, onMounted, onUnmounted, nextTick } from 'vue';
import BScroll from '@better-scroll/core';
import { useDeviceDetection } from '../utils/deviceUtils';
import { useProgrammes } from '../composables/useProgrammes';
import { usePrimeTimeNavigation } from '../utils/primeTimeUtils';
import { channels } from '../utils/channelUtils';

// Components
import MobileHeader from './MobileHeader.vue';
import DesktopHeader from './DesktopHeader.vue';
import MobileFiltersOverlay from './MobileFiltersOverlay.vue';
import MobileProgramView from './MobileProgramView.vue';
import DesktopProgramView from './DesktopProgramView.vue';
import LoadingState from './LoadingState.vue';

export default {
    name: 'TableView',
    components: {
        MobileHeader,
        DesktopHeader,
        MobileFiltersOverlay,
        MobileProgramView,
        DesktopProgramView,
        LoadingState
    },
    setup() {
        const { isMobile } = useDeviceDetection();
        const { programmes, loading, loadAllProgrammes, getProgrammesForChannelAndPrimeTime } = useProgrammes();
        const { currentPrimeTime, nextPrimeTime, previousPrimeTime } = usePrimeTimeNavigation();

        const selectedDate = ref(new Date().toISOString().split('T')[0]);
        const selectedChannels = ref(channels.map(channel => channel.id));
        const showFilters = ref(false);
        const scrollWrapper = ref(null);

        // BetterScroll instance
        const bs = ref(null);

        const filteredChannels = computed(() => {
            if (selectedChannels.value.length === 0) {
                return channels;
            }
            return channels.filter(channel =>
                selectedChannels.value.includes(channel.id)
            );
        });

        // Initialize BetterScroll
        const initScroll = () => {
            if (!isMobile.value || !scrollWrapper.value) return;
            nextTick(() => {
                if (bs.value) {
                    bs.value.destroy();
                }

                bs.value = new BScroll(scrollWrapper.value, {
                    scrollY: true,
                    scrollX: true,
                    click: true,
                    tap: true,
                    bounce: {
                        top: true,
                        bottom: true
                    },
                    probeType: 3,
                    mouseWheel: true,
                    // Important: Allow event propagation for certain elements
                    preventDefault: false, // Changed to false to allow native behavior
                    stopPropagation: false, // Allow event bubbling
                    // Better mobile configuration
                    momentum: true,
                    momentumLimitTime: 300,
                    momentumLimitDistance: 15,
                    swipeBounceTime: 500,
                    swipeTime: 2000,
                    deceleration: 0.0015,
                    // Mouse wheel config
                    mouseWheel: {
                        speed: 20,
                        invert: false,
                        easeTime: 300
                    }
                });

                // Add horizontal swipe detection for prime time navigation
                bs.value.on('scrollEnd', (position) => {
                    // You can add horizontal swipe detection here if needed
                    console.log('Scroll ended at:', position.y);
                });

                // Enable pull-down to refresh feeling (though we don't have the functionality)
                bs.value.on('scroll', (position) => {
                    console.log('Scroll ended at:', position.y);
                    if (position.y > 80) {
                        // User pulled down enough - could trigger refresh here
                        location.reload();
                    }
                });
            });
        };

        // Refresh scroll when data changes
        const refreshScroll = () => {
            if (bs.value) {
                nextTick(() => {
                    bs.value.refresh();
                });
            }
        };

        const toggleFilters = () => {
            showFilters.value = !showFilters.value;
        };

        const applyFilters = () => {
            showFilters.value = false;
            loadAllProgrammes(selectedDate.value);
        };

        const resetFilters = () => {
            selectedDate.value = new Date().toISOString().split('T')[0];
            selectedChannels.value = channels.map(channel => channel.id);
            showFilters.value = false;
            currentPrimeTime.value = 1;
            loadAllProgrammes(selectedDate.value);
        };

        // Load initial data
        loadAllProgrammes(selectedDate.value);

        // Watch for changes that require scroll refresh
        watch([programmes, currentPrimeTime], () => {
            refreshScroll();
        });

        watch(isMobile, (newVal) => {
            if (newVal) {
                initScroll();
            } else if (bs.value) {
                bs.value.destroy();
                bs.value = null;
            }
        });

        // Watch loading state to refresh scroll when data loads
        watch(loading, (newVal) => {
            if (!newVal) {
                refreshScroll();
            }
        });

        // Lifecycle
        onMounted(() => {
            if (isMobile.value) {
                // Small delay to ensure DOM is ready
                setTimeout(() => {
                    initScroll();
                }, 100);
            }
        });

        onUnmounted(() => {
            if (bs.value) {
                bs.value.destroy();
            }
        });

        return {
            isMobile,
            selectedDate,
            selectedChannels,
            showFilters,
            programmes,
            loading,
            currentPrimeTime,
            channels,
            filteredChannels,
            scrollWrapper,
            toggleFilters,
            applyFilters,
            resetFilters,
            nextPrimeTime,
            previousPrimeTime,
            getProgrammesForChannelAndPrimeTime
        };
    }
};
</script>

<style scoped>
.table-view {
    background: white;
    border-radius: 15px;
    padding: 20px;
    box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
    display: flex;
    flex-direction: column;
    overflow: scroll;
    /* Allow touch events to propagate */
    touch-action: pan-y;
}

.program-grid {
    flex: 1;
    display: flex;
    flex-direction: column;
    min-height: 0;
    /* Important: Allow touch events */
    touch-action: pan-y;
}

/* BetterScroll wrapper styles for mobile */
.program-grid-mobile {
    height: calc(100vh - 180px);
    position: relative;
    /* Ensure touch events work */
    touch-action: pan-y;
}

.scroll-wrapper {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    bottom: 0;
    overflow: hidden;
    /* Allow touch events */
    touch-action: pan-y;
    -webkit-overflow-scrolling: touch;
}

.scroll-content {
    min-height: 100%;
    /* Ensure content is touchable */
    touch-action: pan-y;
}

/* Ensure all interactive elements are clickable */
.scroll-content ::v-deep(*) {
    touch-action: pan-y;
}

/* Mobile specific */
@media (max-width: 768px) {
    .table-view {
        padding: 15px;
        height: 100vh;
        position: relative;
    }

    .program-grid-mobile {
        height: calc(100vh - 140px);
    }
}

/* Improve touch targets */
@media (max-width: 768px) {

    .table-view ::v-deep(.program-card),
    .table-view ::v-deep(.channel-header-mobile)
    {
        min-height: 44px;
        /* Apple's recommended minimum touch target size */
    }
}
</style>