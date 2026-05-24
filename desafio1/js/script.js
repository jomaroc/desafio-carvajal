//Definición de constantes para el llamado a las apis
const JOKE_API = 'https://v2.jokeapi.dev/joke/Programming?type=single';
const FOX_API = 'https://randomfox.ca/floof/';

//Carga las funciones changeJoke y changeFox
function preLoad() {
  changeJoke();
  changeFox();
}

//Función que hace llamado a la API de chistes
async function changeJoke() {
  divJoke = document.getElementById("joke");
  divJoke.innerHTML = `<center><img id="loader" width="100px" height="100px" src="images/loader.gif" alt="Loading..."/></center>`;
  try {
    const res = await fetch(JOKE_API);

    if (!res.ok) {
      throw new Error(`HTTP ${res.status} — No se pudo contactar JokeAPI`);
    }
    const data = await res.json();

    if (!data.joke) {
      throw new Error('La API no devolvió ningún chiste');
    }
    document.getElementById('joke').innerHTML = `
      ${data.joke}
    `;
  } catch (err) {
    document.getElementById('joke').innerHTML = `
      Error al cargar el chiste
    `;
  }
}


//Función que hace llamado a la API de imágenes de zorros
async function changeFox() {
  divFox = document.getElementById("fox");
  divFox.innerHTML = `<center><img id="loader" width="100px" height="100px" src="images/loader.gif" alt="Loading..."/></center>`;
  try {
    const res = await fetch(FOX_API);

    if (!res.ok) {
      throw new Error(`HTTP ${res.status} — No se pudo contactar RandomFox`);
    }
    const data = await res.json();

    if (!data.image) {
      throw new Error('La API no devolvió ninguna imagen');
    }
    document.getElementById('fox').innerHTML = `
      <img
        id="fox-img"
        src="${data.image}"
        alt="Zorro aleatorio"
        loading="lazy"
      />
    `;
  } catch (err) {
    document.getElementById('fox').innerHTML = `
      Error al cargar la imagen
    `;
  }
}
