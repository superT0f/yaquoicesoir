import { ref } from 'vue';

export const useProgrammes = () => {
  const programmes = ref([]);
  const loading = ref(false);

  const loadAllProgrammes = async (selectedDate) => {
    loading.value = true;
    try {
      const response = await fetch(
        `https://yaquoicesoir.prigent.site/api/programmes.php?date=${selectedDate}`
      );
      const data = await response.json();
      programmes.value = data.programmes || [];
    } catch (error) {
      console.error('Erreur de chargement:', error);
      programmes.value = [];
    }
    loading.value = false;
  };

  const getProgrammesForChannelAndPrimeTime = (channelId, primeTime) => {
    if (!programmes.value || !Array.isArray(programmes.value)) {
      return [];
    }
    return programmes.value.filter(prog => 
      prog.channel_id === channelId && prog.prime_time_slot === primeTime
    );
  };

  return {
    programmes,
    loading,
    loadAllProgrammes,
    getProgrammesForChannelAndPrimeTime
  };
};