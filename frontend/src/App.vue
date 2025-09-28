<template>
  <div id="app" class="container-fluid">
    <header class="my-4">
      <h1 class="text-center">📺 YaQuoiCeSoir</h1>
      <!-- <p class="text-center text-white">programmes TV</p> -->
    </header>

    <main>
      <TableView />
    </main>

    <Footer />
  </div>
</template>

<script>
import TableView from './components/TableView.vue'
import Footer from './components/Footer.vue'

export default {
  name: 'App',
  components: {
    TableView,
    Footer
  }
}
</script>

<style>
#app {
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  background: linear-gradient(135deg, #ced7fd 80%, lightgray 100%);
  min-height: 100vh;
  padding: 20px;
  display: flex;
  flex-direction: column;
}

header h1 {
  color: white;
  text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
  text-align: center;
}

main {
  flex: 1;
}
</style>