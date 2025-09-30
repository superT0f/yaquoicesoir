import { ref } from 'vue';

export const getPrimeTimeLabel = (slot) => {
  const labels = {
    1: '🕣21h',
    2: '🕙22h30', 
    3: '🕛00h'
  };
  return labels[slot] || `Créneau ${slot}`;
};

export const usePrimeTimeNavigation = () => {
  const currentPrimeTime = ref(1);

  const nextPrimeTime = () => {
    if (currentPrimeTime.value < 3) {
      currentPrimeTime.value++;
    }
  };

  const previousPrimeTime = () => {
    if (currentPrimeTime.value > 1) {
      currentPrimeTime.value--;
    }
  };

  return {
    currentPrimeTime,
    nextPrimeTime,
    previousPrimeTime
  };
};