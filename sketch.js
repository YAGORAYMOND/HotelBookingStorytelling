//////////////
//CARGAR DATOS
///////////////

// envez de cargar el csv, cargaré solo los porcentages a representar
// ya que es lo único que necesitamos para el tipo de grafico que haremos y simplifica el workflow
//Los creo como variables globales y luego las ire llamando en los diferentes contextos.

let cancelacion_global = 37.5;

let antelacion = ["0-7", "8-30", "31-90", "91-180", "181+"];

let tasa_global = [9.7, 28.1, 37.9, 44.9, 57.2];

let tasa_sin_deposito = [9.2, 26.3, 32.4, 35.0, 38.5];

let tasa_no_reembolsable = [85.1, 96.6, 99.8, 98.9, 99.9];

/////////
// CREAR CANVAS
/////////

//1. creo Canvas de las dimensiones de la pantalla
function setup() {
  createCanvas(windowWidth, windowHeight);
}

//2. para que adapte la medida de la pantalla en caso que la cambiemos despues de cargar
function windowResized() {
  resizeCanvas(windowWidth, windowHeight);
}

/////
// CREAR 4 ESCENAS NAVEGABLES 
/////
// (las 4 etapas que navegamos) 
let escena = 0;

function navegacion() {
  let separacion = 25;

  noStroke();

  for (let i = 0; i < 4; i++) {

    if (i === escena) {
      fill(255);
    } else {
      fill(80);
    }

    circle(
      width / 2 + (i - 1.5) * separacion,
      height * 0.925,
      10
    );
  }
}



/////
// FUNCIÓN PARA CLICAR LOS CIRCULOS
/////
//https://p5js.org/es/reference/p5/mousePressed/
//
//si clcamos en la zona en que esta el punto de la Escena dedinido en navegacion() (corrdenadas mouseX, mouseY encajan con als de la posicion de uno de los 4 circulos (px, py) en <10px, cambiamos a esta escena))
function mousePressed() {

  let separacion = 25;

  for (let i = 0; i < 4; i++) {

    let px = width / 2 + (i - 1.5) * separacion;
    let py = height * 0.925;

    if (dist(mouseX, mouseY, px, py) < 10) {
      escena = i;
    }
  }
}


///////
// FUNCIÓN PRINCIPAL DE DRAW
///////
// - Crea fondo negro
// - Crea zonas separadas (titulo y graficos y navegación)
// - Carga una de las 4 funciones de escena:
  // (contexto, hallazgo, contraste, conclusión)
  // definidas mas adelante donde hay los contenidos

function draw() {
  background(0); //fondo negro

  noFill();
  stroke(100);

  //PROVISIONAL, SOLO PARA VER LAS ZONAS DONDE IRÁ CADA COSA, COMENTAR AL FINAL.
  // // Zona título
  // rect(0, 0, width, height * 0.15);

  // // Zona visualización
  // rect(0, height * 0.15, width, height * 0.70);

  // // Zona navegación
  // rect(0, height * 0.85, width, height * 0.15);


  //CARGAR UNA DE LAS 4 ESCENAS EN FUNCIÓN DE LA VARIABLE ESCENA QUE HAYA DEFINIDO mousePressed()
  if (escena === 0) {contexto();}
  
  if (escena === 1) {hallazgo();}
  
  if (escena === 2) {contraste();}
  
  if (escena === 3) {conclusion();}
  
  
  // Dibujar los puntos de navegación
  navegacion();
}






//////
// ESCENA 0: CONTEXTO
/////
let progreso_contexto = 0; //inicializar animación
function contexto() {

  //1. ANIMACIÓN:
  // Animación de crecimiento de la variable(a cada vez que se carga le sumamos un 2% del total) hasta que es mayor que 1 que nos quedamos en *1
  // https://p5js.org/tutorials/variables-and-change/
  progreso_contexto = min(progreso_contexto + 0.01, 1);
  // multiplicamos este valor tanto por el valor del width del rectangulo como por el valor de % de la barra
  
 //----------------------------------------------
  
  //2. POSICIONAMIENTO CONTENIDO
    // Dimensiones y posición
  let w = width * 0.6;
  let h = height * 0.08;
  let x = (width - w) / 2;
  let y = height * 0.35;

 //----------------------------------------------

  //3. TITULO de la escena
  fill(255);
  noStroke();
  textAlign(CENTER, CENTER);
  textStyle(BOLD);
  textSize(min(height * 0.045, width * 0.035));
  
  text(
    "Una reserva no siempre acaba en una estancia",
    width / 2,
    height * 0.075
  );

 //----------------------------------------------

  //4. REPRESENTACIÓN DE LA BARRA:
  noStroke(); //elimino el contorno de los rectangulos (rect)
  
  // Total de reservas
  fill(80);
  rect(x, y, w, h);
  
  // Reservas canceladas
  fill(255, 60, 60);
  rect(x, y, w * cancelacion_global*progreso_contexto / 100, h);

  //----------------------------------------------

  //5. REPRESENTACIÓN DEL TEXTO DEBAJO LA BARRA
  // Porcentaje de cancelación
  textAlign(LEFT, TOP);
  textSize(height * 0.09);
  textStyle(BOLD);
  fill(255, 60, 60);
  
  text((cancelacion_global*progreso_contexto).toFixed(1) + "%", x, y + h + height * 0.02); 
  //Añado *progreso_contexto para que sea animado
  //pongo un .toFixed(1) para q solo tenga un decimal, sino marea
  
  // Texto descriptivo
  textSize(height * 0.04);
  textStyle(NORMAL);
  fill(255);
  
  text(
    "de las reservas se cancelan",
    x,
    y + h + height * 0.13
  );
}








//////////////////////////
// ESCENA 1: HALLAZGO
//////////////////////////
let progreso_contexto1 = 0; //inicializamos progreso animación
function hallazgo() {

  //1. ANIMACIÓN:
  progreso_contexto1 = min(progreso_contexto1 + 0.01, 1);
    
  //----------------------------------------------

  //2. POSICIONAMIENTO CONTENIDO
  let x = width * 0.15;
  let y = height * 0.72;
  let w = width * 0.70;
  let h = height * 0.45;
  let separacion = w / antelacion.length;
  let ancho_barra = separacion * 0.6;

  //----------------------------------------------

  //3. TITULO de la escena
  fill(255);//Blanco
  noStroke();
  textAlign(CENTER, CENTER); //centrado hroizontal y vertical resoecto altextSize pasado (Del decuadro)
  textStyle(BOLD); //
  textSize(min(height * 0.045, width * 0.035));
  
  text(
    "¿Reservar antes significa cancelar más?",
    width / 2, //
    height * 0.075
  );
  
  //----------------------------------------------

  //4. GRAFICO DE BARRAS
  //itero todos los elemento (barras) de antelación
  for (let i = 0; i < antelacion.length; i+=1) {
    //iteramos las diferentes antelaciones y para cada una dibujamos barra y porcentage:

    //4.1. DIBUJAR BARRA
    //para cada elemento calculo la altura de barra y su posición.
    let altura_barra = h * tasa_global[i] / 100;
    let posicion_x = x + i * separacion + separacion * 0.2;
    noStroke(); //barras sin borde
    fill(255, 60, 60); //de color rojo
    //dibujo la barra
    rect(
      posicion_x,
      y - altura_barra*progreso_contexto1, //como se define la posición por coord sup, izq, si no actualizo este valor, las barras crecen de arriba hacia abajo...
      //OBS: para encontrar solución a este problema he usado IA generativa. Una vez veo la solución me ha parecido obvia...
      ancho_barra,
      altura_barra*progreso_contexto1
    );

    // 4.2 PORCENTAGES ENCIMA LA BARRA
    //pongo un if y no los represento hasta que no hayan
    // acabado de crecer las barras
    // es decir cuando progreso_contexto1===1
    if(progreso_contexto1===1){
      fill(255);
      textStyle(BOLD);
      textAlign(CENTER, BOTTOM);
      textSize(min(height * 0.03, ancho_barra * 0.4)); //me quedaba solapado en tamaños pequeños, lo vinculo al ancho de barra apartre del height (consultado a IA generativa)
    
      text(
        tasa_global[i] + "%", //porcentages de cada antelación
        posicion_x + ancho_barra / 2,
        y - altura_barra - 8
      );
    }

    //4.3 VALORES DEL EJE X
    // Intervalo de antelación debajo de la barra
    fill(255);
    textStyle(NORMAL);
    textAlign(CENTER, TOP);
    textSize(min(height * 0.025, separacion * 0.25));//me quedaba solapado en tamaños pequeños, lo vinculo al ancho de barra apartre del height (consultado a IA generativa)
    text(
      antelacion[i],
      posicion_x + ancho_barra / 2,
      y + 10
    );
  }

  //4.4. TITULO DEL EJE X
  text(
    "Antelación de la reserva (días)",
    width / 2,
    y + height * 0.085
  );

  // 4.5 TÍTULO EJE Y
  //Al usar translate y rotate, uso push() y pop() para que esto no se aplique a los siguientes elementos que dibuje (aunque no hay mas en esta escena, son buenas prácticas...)
  // https://p5js.org/reference/p5/push/
  push();
  translate(x - width * 0.07, y - h / 2);
  rotate(-HALF_PI); //rotar texto de Y
  text("Tasa de cancelación (%)", 0, 0);
  pop();

}








//////
// ESCENA 2: CONTRASTE
/////
let progreso_contexto2 = 0; //inicializamos progreso animación
function contraste() {
  //1. ANIMACIÓN:
  // Por requisitos de diseño esta vez la variable de progreso no va de 0 a 1 
  // sino de 0 a n_elementos en el grafico de la linea (ver la funcion linea para seguir entendiendo)
  // OBS. Con los datos que queremos representar irá entre 0 y 4.
  progreso_contexto2 = min(progreso_contexto2 + 0.02, antelacion.length - 1
);
    
  //----------------------------------------------

  //2. POSICIONAMIENTO CONTENIDO
  let h = height * 0.45;
  let w = min(width * 0.70, h * 2); //añado una limitacion mas para el aspect ratio no quede demasiado alargado, no puede ser mayor a 2 veces la altura (2:1)
  let x = (width - w) / 2;
  let y = height * 0.72;
  let separacion = w / antelacion.length;
  
  //----------------------------------------------

  //3. TITULO de la escena
  fill(255);//Blanco
  noStroke();
  textAlign(CENTER, CENTER); //centrado hroizontal y vertical resoecto altextSize pasado (Del decuadro)
  textStyle(BOLD); //
  textSize(min(height * 0.045, width * 0.035));
  
  text(
    "¿Esta tendencia se mantiene si \n el cliente ha pagado un depósito?",
    width / 2, //
    height * 0.075
  );

    //----------------------------------------------

  //4. DISCLAIMER EXCLUSIÓN
  // nota a pie de gráfico
  fill(180);
  noStroke();
  textStyle(ITALIC);
  textAlign(CENTER, CENTER);
  textSize(min(height * 0.016, width * 0.012));
  
  text(
    "* No se representan las reservas con depósito reembolsable, ya que solo representan el 0,14 % del total.",
    width / 2,
    height * 0.83
  );

  //----------------------------------------------
  
  //5. LINEPLOT ANIMADO
  // Base: https://stackoverflow.com/questions/60738422/how-to-draw-line-slowly-from-a-point-to-another-point-in-p5/60741394
  // https://stackoverflow.com/questions/60032243/drawing-animated-lines-in-sequence-p5-js

  //CREO UNA FUNCIÓN QUE DIBUJA LINEAS
  function linea_animada(tasas, 
                         color_linea, 
                         x, y, h, separacion, //poaición en el canvas de la linea
                         nombre //titulo de la condición
                        ) {

    stroke(color_linea); //definir el color de la linea (variable entrada fn())
    strokeWeight(3); //grueso linea
    //recorre todos los puntos a representar (es decir 5 en nuestro caso)
    for (let i = 0; i < tasas.length - 1; i+=1) {
      //Sacamos las coordenadas de inicio y fin de la linea
      //  - Coordenadas del punto inicial
      let x1 = x + (i + 0.5) * separacion;
      let y1 = y - h * tasas[i] / 100;
      //  - Coordenadas del punto final
      let x2 = x + (i + 1.5) * separacion;
      let y2 = y - h * tasas[i + 1] / 100;
  
      // Creamos una variable de progreso de la animación individual.
      // La variable "progreso_contexto2" va entre 0 y 4.
      // Restamos "i" para obtener el progreso de cada segmento
      // (p. ej., si progreso_contexto2 = 2.342 e i = 2,
      // el progreso del segmento será 2.342 - 2 = 0.342).
      // Finalmente, usamos constrain() para limitar "progreso_linea"
      // entre 0 y 1, evitando valores negativos o superiores a 1.
      // Esto nos sirve porque en cada fotograma recorremos los 4 segmentos:
      // los anteriores se representan completos (progreso = 1),
      // el actual se representa parcialmente mediante lerp()
      // y los posteriores no se representan (progreso = 0).
      // https://p5js.org/reference/p5/constrain/
      // https://stackoverflow.com/questions/60032243/drawing-animated-lines-in-sequence-p5-js
      let progreso_linea = constrain(progreso_contexto2 - i, 0, 1);

      //DIBUJO LINEA
      // Dibujar el segmento con line.
      if (progreso_linea > 0) {
        line(
          x1,
          y1,
          lerp(x1, x2, progreso_linea), //calclar el numero xi en base a inicio, fin, porcentage de progreso (tanto por 1) https://p5js.org/reference/p5/lerp/
          lerp(y1, y2, progreso_linea)
        );

          
        // ETIQUETA ANIMADA
        // representamos el nombre en el extremo derecho de la linea
        // con un ofset de 10px hacia la derecha.
        if (i === min(
            floor(progreso_contexto2), // Obtenemos el índice del segmento que se está animando
            tasas.length - 2)) // Limitamos el índice al último segmento para que la etiqueta no desaparezca al finalizar la animación
        {
          noStroke();
          fill(color_linea);
          textStyle(BOLD);
          textAlign(LEFT, CENTER);
          textSize(min(height * 0.025, width * 0.018));
        
          text(
            nombre,
            lerp(x1, x2, progreso_linea) + 10, //posición de la cabeza de linea + 10 px
            lerp(y1, y2, progreso_linea)
          );
        }
       
      }
    }
  }
  
  // REPRESENTAMOS AMBAS LINEAS llamando a la función con unn color y un nombre de variables listas "tasas"
  linea_animada(tasa_sin_deposito, 
                color(70, 150, 255), //azul (ni verde ni rojo, reservados a bueno y malo)
                x, y, h, separacion,
                "Reservas\nsin depósito"
               );
  
  linea_animada(tasa_no_reembolsable, 
                color(255, 166, 64), //amarillo (ni verde ni rojo, reservados a bueno y malo)
                x, y, h, separacion,
               "Reservas con\ndepósito no\nreembolsable"
               );

  //----------------------------------------------
  
  //6. REPRESENTACIÓN EJES:
  
  stroke(180);
  strokeWeight(1);
  
  // Eje X
  line(x, y, x + w, y);
  
  // Eje Y
  line(x, y, x, y - h);
  
  // VALORES DEL EJE Y (0-100%)
  // incrementos de 20/
  for (let i = 0; i <= 100; i += 20) {
  
    let posicion_y = y - h * i / 100;
  
    // Marca del eje
    stroke(180);
    line(x - 5, posicion_y, x, posicion_y);
  
    // Porcentaje
    noStroke();
    fill(255);
    textStyle(NORMAL);
    textAlign(RIGHT, CENTER);
    textSize(min(height * 0.025, width * 0.018));
  
    text(i + "%", x - 10, posicion_y);
  }
  
  // VALORES DEL EJE X
  textAlign(CENTER, TOP);
  
  for (let i = 0; i < antelacion.length; i++) {
    text(
      antelacion[i],
      x + (i + 0.5) * separacion,
      y + 10
    );
  }
  
  // TITULO EJE X
  textAlign(CENTER, CENTER);
  text(
    "Antelación de la reserva (días)",
    width / 2,
    y + height * 0.065
  );
  
  // TITULO EJE Y
  push();
  translate(x - width * 0.10, y - h / 2);
  rotate(-HALF_PI);
  text("Tasa de cancelación (%)", 0, 0);
  pop();
}







//////
// ESCENA 3: CONCLUSIÓN
/////
let progreso_contexto3=0
function conclusion() {

  //0. ANIMACIÓN 
  progreso_contexto3 = min(progreso_contexto3 + 0.01, 1);


  //1. POSICIONAMIENTO CONTENIDO
  let centros = [width * 0.28, width * 0.72];
  let ancho_barra = width * 0.36;
  let alto_barra = height * 0.045;
  let centro_izquierda = width * 0.28;
  let centro_derecha = width * 0.72;
  
  //----------------------------------------------

  //2. TITULO de la escena
  fill(255);//Blanco
  noStroke();
  textAlign(CENTER, CENTER); //centrado hroizontal y vertical resoecto altextSize pasado (Del decuadro)
  textStyle(BOLD); //
  textSize(min(height * 0.045, width * 0.035));
  
  text(
    "100 reservas no equivalen a 100 estancias",
    width / 2, //
    height * 0.075
  );

  //----------------------------------------------

  // 3. SUBTÍTULO
  noStroke();
  fill(180);
  textStyle(NORMAL);
  textAlign(CENTER, CENTER);
  textSize(min(height * 0.028, width * 0.022));
  
  text(
    "Estimación basada en las tasas históricas de reservas sin depósito",
    width / 2,
    height * 0.22
  );

  //----------------------------------------------

  // 4. CUERPO: BARRAS
  // DIMENSIONES Y POSICIONAMIENTO

  noStroke(); //No bordes de barra

  // 4.1 BLOQUE IZQUIERDA (0-7 días)

  // Título
  fill(255);
  textStyle(BOLD);
  textAlign(CENTER, CENTER);
  textSize(min(height * 0.035, width * 0.023));
  text("0-7 días de antelación", centro_izquierda, height * 0.32);
  
  // Número de reservas no canceladas
  fill(80, 200, 120);
  textSize(min(height * 0.12, width * 0.09));
  text(round((100 - tasa_sin_deposito[0]) * progreso_contexto3), centro_izquierda, height * 0.42); //animado
  
  // Texto descriptivo
  fill(180);
  textStyle(NORMAL);
  textSize(min(height * 0.03, width * 0.022));
  text("reservas no canceladas", centro_izquierda, height * 0.50);
  
  // Barra roja (total)
  fill(255, 60, 60);
  rect(centro_izquierda - ancho_barra / 2, height * 0.55,
       ancho_barra, alto_barra);
  
  // Barra verde (reservas no canceladas)
  fill(80, 200, 120);
  rect(centro_izquierda - ancho_barra / 2, height * 0.55,
     ancho_barra * (100 - tasa_sin_deposito[0]) / 100 * progreso_contexto3,
     alto_barra); 


  

  // 4.2. BLOQUE DERECHA (181+ días)

  // Título
  fill(255);
  textStyle(BOLD);
  textAlign(CENTER, CENTER);
  textSize(min(height * 0.035, width * 0.023));
  text("Más de 180 días de antelación", centro_derecha, height * 0.32);
  
  // Número de reservas no canceladas
  fill(80, 200, 120);
  textSize(min(height * 0.12, width * 0.09));
  text(round((100 - tasa_sin_deposito[4]) * progreso_contexto3), centro_derecha, height * 0.42); //animado
  
  // Texto descriptivo
  fill(180);
  textStyle(NORMAL);
  textSize(min(height * 0.03, width * 0.022));
  text("reservas no canceladas", centro_derecha, height * 0.50);
  
  // Barra roja (total)
  fill(255, 60, 60);
  rect(centro_derecha - ancho_barra / 2, height * 0.55,
       ancho_barra, alto_barra);
  
  // Barra verde (reservas no canceladas)
  fill(80, 200, 120);
  rect(centro_derecha - ancho_barra / 2, height * 0.55,
     ancho_barra * (100 - tasa_sin_deposito[4]) / 100 * progreso_contexto3,
     alto_barra); //barra verde animada en ancho


  //----------------------------------------------

  // 5. CONCLUSIÓN
  
  // LÍNEA SEPARADORA
  stroke(80);
  strokeWeight(1);
  line(width * 0.10, height * 0.64, width * 0.90, height * 0.64);
  
  // CONCLUSIÓN
  noStroke();
  fill(255);
  textStyle(BOLD);
  textAlign(CENTER, CENTER);
  textSize(min(height * 0.035, width * 0.025));

  //lo pongo dentro un if y aparece cuando el progreso llega a 1:
  if (progreso_contexto3 === 1) {
    text(
      "Considerar la antelación puede mejorar las previsiones\n" +
      "de ocupación y la planificación hotelera.",
      width / 2,
      height * 0.74
    );
  }
  
}