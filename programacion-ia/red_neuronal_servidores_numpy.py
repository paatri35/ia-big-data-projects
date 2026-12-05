#Importamos la librerías necesarias para el desarrollo de la red neuronal y para la visualización de los resultados

import numpy as np
import matplotlib.pyplot as plt


#Función de activación sigmoide
def sigmoid(x):
    return 1/(1+np.exp(-x))

#Función de activación sigmoide derivada
def sigmoid_derivate(x):
    return x * (1-x)

#Datos de entrada 
x = np.array([
    [10, 20, 15],
    [20, 30, 25],
    [30, 25, 20],
    [40, 35, 30],
    [50, 45, 40],
    [60, 50, 45],
    [70, 65, 60],
    [80, 75, 70],
    [90, 85, 80],
    [95, 90, 95]
])

#Datos de salida
y = np.array([
    [0], [0], [0], [0], [0],
    [0], [1], [1], [1], [1]
])

# Normalizamos los porcentajes (0-100 -> 0-1) para que la sigmoide no se sature
x_norm = x / 100.0

#Iniciamos pesos y bias aleatoriamente
np.random.seed(0)

#Capa 1: 3 entradas, 4 neuronas ocultas
pesos1 = np.random.rand(3,4)
sesgos1 = np.random.rand(1,4)

#Capa 2: 4 neuronas ocultas, 1 salida
pesos2 = np.random.rand(4,1)
sesgos2 = np.random.rand(1,1)

#Función de propagación hacia adelante
def forward(x, pesos1, sesgos1, pesos2, sesgos2):
    
    z1 = np.dot(x, pesos1) + sesgos1
    a1 = sigmoid(z1)

    z2 = np.dot(a1, pesos2) + sesgos2
    a2 = sigmoid(z2)

    return a1, a2

#Función de error cuadrático medio
def mse(y_real, y_pred):
    return np.mean((y_real - y_pred) ** 2)


print("\nPredicciones iniciales:")
a1, a2 = forward(x, pesos1, sesgos1, pesos2, sesgos2)
print(mse(y, a2))

#Parámetros de entrenamiento
epocas = 10000
learning_rate = 0.1

#Listas para guardas el error cada 1.000 épocas. Para representar en las gráficas
historial_mse=[]
epocas_registradas=[]

print("Entrenamiento de la red neuronal...")

for epoca in range(epocas):
    #Propagación hacia delante
    a1,a2 = forward(x_norm, pesos1, sesgos1, pesos2, sesgos2)

    #Cálculo del error y mse
    error = y - a2
    error_mse = mse(y, a2)

    #Retropropagación (backpropagation)
    d_salida = error * sigmoid_derivate(a2)
    error_oculta = np.dot(d_salida, pesos2.T)
    d_oculta = error_oculta * sigmoid_derivate(a1)

    #Actualización de pesos y sesgos
    pesos2 += np.dot(a1.T, d_salida) * learning_rate
    sesgos2 += np.sum(d_salida, axis=0, keepdims=True) * learning_rate

    pesos1 += np.dot(x.T, d_oculta) * learning_rate
    sesgos1 += np.sum(d_oculta, axis=0, keepdims=True) * learning_rate

    #Mostrar y guardar el error cada 1.000 epocas
    if epoca % 1000 == 0:
        print(f"Epoca {epoca} - MSE: {error_mse:.6f}")
        historial_mse.append(error_mse)
        epocas_registradas.append(epoca)


#Predicciones finales
_, a2 = forward(x_norm, pesos1, sesgos1, pesos2, sesgos2)

print("\nPredicciones finales tras el entrenamiento:")
for i, (entrada, real, pred) in enumerate(zip(x,y,a2)):
    estado = "Riesgo" if pred[0] >= 0.5 else "Normal"
print(f"Servidor {i+1:2d} {entrada} -> Real: {int(real[0])} - Predicción: {pred[0]:.4f} ({estado})")

#Predicciones de nuevos servidores
nuevos_servidores = np.array([
    [12, 25, 20],
    [75, 70, 65],
    [92, 88, 90]
    ])

_, pred_nuevos = forward(nuevos_servidores / 100.0, pesos1, sesgos1, pesos2, sesgos2)
for i, (srv, pred) in enumerate(zip(nuevos_servidores, pred_nuevos)):
    estado = "Riesgo" if pred[0] >= 0.5 else "Normal"
    print(f"Nuevo Servidor {i+1:2d} {srv} -> Probabilidad de riesgo: {pred[0]:.4f} ({estado})")


#Gráfica
plt.figure(figsize=(8,4))
plt.plot(epocas_registradas, historial_mse, marker='o')
plt.title("Evolucion del error durante el entrenamiento")
plt.xlabel("Época")
plt.ylabel("MSE")
plt.grid(True)
plt.tight_layout()
plt.show()



