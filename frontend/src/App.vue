<template>
  <div id="app" class="container-fluid">
    <header class="my-4">
      <h1 class="text-center">📺 YaQuoiCeSoir</h1>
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
html,
body {
  height: 100%;
  margin: 0;
  padding: 0;

}

#app {
  height: 100vh;

  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
  background: linear-gradient(135deg, #ced7fd 80%, lightgray 100%);
  min-height: 100vh;
  padding: 15px;
}

header h1 {
  color: white;
  text-shadow: 2px 2px 4px rgba(0, 0, 0, 0.3);
  text-align: center;
  font-size: 1.5rem;
  margin-bottom: 0.5rem;
}

/* Improved mobile responsiveness */
@media (max-width: 768px) {
  body {
      overflow: hidden;
  }
  #app {
    padding: 0 10px 10px 10px;
      overflow: hidden;
  }

  header h1 {
    font-size: 1.3rem;
  }
}
</style>