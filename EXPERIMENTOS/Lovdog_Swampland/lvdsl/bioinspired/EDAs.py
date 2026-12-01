import numpy as np
from deap import base, creator, tools
from ..xp import xp
from ..k_theory.potentials import set_evaluation_mode

def meallike_repr(cls):
    def __repr__(self):
        # Extraemos los atributos definidos en el __init__
        params = ", ".join([f"{k}={v}" for k, v in self.__dict__.items()
                           if not k.startswith('_') and k != 'toolbox'])
        return f"{self.__class__.__name__}({params})"

    cls.__repr__ = __repr__
    cls.__str__ = __repr__
    return cls

@meallike_repr
class UMDA:
    def __init__(self, epoch=100, pop_size=50, selection_ratio=0.2):
        self.epoch = epoch
        self.pop_size = pop_size
        self.sel_ratio = selection_ratio

        # Evitar re-crear clases si se llama múltiples veces
        if not hasattr(creator, "FitnessMin"):
            creator.create("FitnessMin", base.Fitness, weights=(-1.0,))
            creator.create("Individual", list, fitness=creator.FitnessMin)

        self.toolbox = base.Toolbox()

    def solve(self, problem_dict):
        set_evaluation_mode(vectorized=True)
        try:
            lb = problem_dict['bounds'].lb
            ub = problem_dict['bounds'].ub
            fit_func = problem_dict['obj_func']
            dim = len(lb)

            # Población inicial
            pop = [creator.Individual(np.random.uniform(lb, ub, dim).tolist()) for _ in range(self.pop_size)]

            for g in range(self.epoch):
                # EVALUACIÓN VECTORIZADA: Convertimos a CuPy una sola vez por generación
                pop_matrix = xp.array([list(ind) for ind in pop])
                fitnesses = fit_func(pop_matrix)

                for ind, fit in zip(pop, fitnesses):
                    ind.fitness.values = (float(fit),)

                # Selección del top (UMDA se basa en la élite para re-estimar)
                selected = tools.selBest(pop, int(self.pop_size * self.sel_ratio))

                # Estimación de la distribución en GPU
                sel_matrix = xp.array([list(ind) for ind in selected])
                mu = xp.mean(sel_matrix, axis=0)
                sigma = xp.std(sel_matrix, axis=0) + 1e-6

                # Generar siguiente generación
                pop = []
                for _ in range(self.pop_size):
                    # Muestreo y clipping físico
                    child = np.random.normal(xp.asnumpy(mu), xp.asnumpy(sigma))
                    child = np.clip(child, lb, ub)
                    pop.append(creator.Individual(child.tolist()))

            best_ind = tools.selBest(pop, 1)[0]
        finally:
            set_evaluation_mode(vectorized=False)
        return np.array(best_ind), best_ind.fitness.values[0]


@meallike_repr
class PBIL:
    def __init__(self, epoch=100, pop_size=50, learning_rate=0.1,
                 sigma_init=None, K=None, sigma_mode='relaxed'):
        self.epoch = epoch
        self.pop_size = pop_size
        self.lr = learning_rate
        self.sigma_init = sigma_init
        self.K = K
        self.sigma_mode = sigma_mode

        if not hasattr(creator, "FitnessMin"):
            creator.create("FitnessMin", base.Fitness, weights=(-1.0,))
            creator.create("Individual", list, fitness=creator.FitnessMin)

    def solve(self, problem_dict):
        set_evaluation_mode(vectorized=True)
        try:
            lb       = np.array(problem_dict['bounds'].lb)
            ub       = np.array(problem_dict['bounds'].ub)
            fit_func = problem_dict['obj_func']
            dim      = len(lb)

            # Centro inicial: centro del espacio de búsqueda
            mu_vec = (lb + ub) / 2.0

            # sigma inicial: kwarg o derivada del prototipo
            if self.sigma_init is None:
                sigma_vec = (ub - lb) / 4.0
            else:
                sigma_vec = np.broadcast_to(
                    self.sigma_init, lb.shape
                ).astype(float).copy()

            # K: kwarg o pop_size//2
            K = self.K if self.K is not None else max(1, self.pop_size // 2)
            if self.sigma_mode not in ('constant', 'instantaneous', 'relaxed'):
                raise ValueError(
                    f"sigma_mode inválido: {self.sigma_mode!r}. "
                    "Use 'constant', 'instantaneous' o 'relaxed'."
                )

            # Mejor global (elitismo)
            best_global     = None
            best_global_fit = np.inf

            for g in range(self.epoch):
                # 1. Muestreo:  X^k = X + Z,  Z ~ N(0, sigma)   [Ec. pbilc-muestreo]
                pop = []
                for _ in range(self.pop_size):
                    child = np.random.normal(mu_vec, sigma_vec)
                    child = np.clip(child, lb, ub)
                    pop.append(creator.Individual(child.tolist()))

                # 2. Evaluación vectorizada
                pop_matrix = xp.array([list(ind) for ind in pop])
                fitnesses  = fit_func(pop_matrix)

                for ind, fit in zip(pop, fitnesses):
                    ind.fitness.values = (float(fit),)

                # 3. Ranking de la generación
                fits_np    = np.array([float(f) for f in fitnesses])
                sorted_idx = np.argsort(fits_np)

                best1 = np.array(pop[sorted_idx[0]])
                best2 = np.array(pop[sorted_idx[1]]) if self.pop_size > 1 else best1
                worst = np.array(pop[sorted_idx[-1]])

                # 4. Centro:   X <- (1-alpha)X + alpha(best1 + best2 - worst)
                #    [Ec. pbilc-centro]
                target = best1 + best2 - worst
                target = np.clip(target, lb, ub)
                mu_vec = (1.0 - self.lr) * mu_vec + self.lr * target

                # 5. sigma según la opción elegida
                #    [Ec. pbilc-sigma-c  →  'instantaneous']
                #    [Ec. pbilc-sigma-d  →  'relaxed']
                #    'constant'          →  sin actualización (opción A)
                if self.sigma_mode != 'constant':
                    top_K      = np.array([list(pop[i]) for i in sorted_idx[:K]])
                    sigma_inst = np.std(top_K, axis=0)

                    if self.sigma_mode == 'instantaneous':
                        sigma_vec = sigma_inst
                    else:  # 'relaxed'
                        sigma_vec = (1.0 - self.lr) * sigma_vec + self.lr * sigma_inst

                    sigma_vec = np.maximum(sigma_vec, 1e-8)

                # 6. Elitismo global
                if fits_np[sorted_idx[0]] < best_global_fit:
                    best_global_fit = fits_np[sorted_idx[0]]
                    best_global     = pop[sorted_idx[0]]

            if best_global is None:
                best_global = pop[sorted_idx[0]]
        finally:
            set_evaluation_mode(vectorized=False)

        return np.array(best_global), best_global.fitness.values[0]


@meallike_repr
class _PBIL:
    def __init__(self, epoch=100, pop_size=50, learning_rate=0.1):
        self.epoch = epoch
        self.pop_size = pop_size
        self.lr = learning_rate

        if not hasattr(creator, "FitnessMin"):
            creator.create("FitnessMin", base.Fitness, weights=(-1.0,))
            creator.create("Individual", list, fitness=creator.FitnessMin)

    def solve(self, problem_dict):
        set_evaluation_mode(vectorized=True)
        try:
            lb       = np.array(problem_dict['bounds'].lb)
            ub       = np.array(problem_dict['bounds'].ub)
            fit_func = problem_dict['obj_func']
            dim      = len(lb)

            # Vectores de probabilidad (inicializados al centro de los bounds)
            mu_vec    = (lb + ub) / 2.0
            sigma_vec = (ub - lb) / 4.0

            for g in range(self.epoch):
                # Muestreo basado en el vector actual
                pop = []
                for _ in range(self.pop_size):
                    child = np.random.normal(mu_vec, sigma_vec)
                    child = np.clip(child, lb, ub)
                    pop.append(creator.Individual(child.tolist()))

                # Evaluación en GPU
                pop_matrix = xp.array([list(ind) for ind in pop])
                fitnesses = fit_func(pop_matrix)

                for ind, fit in zip(pop, fitnesses):
                    ind.fitness.values = (float(fit),)

                # PBIL: Aprendizaje incremental del mejor
                best_ind = tools.selBest(pop, 1)[0]

                # Actualizamos el vector mu hacia el mejor individuo
                mu_vec = (1.0 - self.lr) * mu_vec + self.lr * np.array(best_ind)

            best_ind = tools.selBest(pop, 1)[0]
        finally:
            set_evaluation_mode(vectorized=False)
        return np.array(best_ind), best_ind.fitness.values[0]

