#include <Rcpp.h>
#include <algorithm>
#include <cmath>
#include <limits>
#include <vector>

using namespace Rcpp;

namespace {

struct PoissonResult {
  int iterations;
  bool converged;
};

PoissonResult solve_streamfunction(
    const NumericMatrix& temperature,
    NumericMatrix& psi,
    const double dx,
    const double dz,
    const double rayleigh,
    const double tolerance,
    const int max_iter,
    const double omega) {
  const int nz = temperature.nrow();
  const int nx = temperature.ncol();
  const double inv_dx2 = 1.0 / (dx * dx);
  const double inv_dz2 = 1.0 / (dz * dz);
  const double denominator = 2.0 * (inv_dx2 + inv_dz2);

  for (int i = 0; i < nx; ++i) {
    psi(0, i) = 0.0;
    psi(nz - 1, i) = 0.0;
  }
  for (int j = 0; j < nz; ++j) {
    psi(j, 0) = 0.0;
    psi(j, nx - 1) = 0.0;
  }
  bool converged = false;
  int iteration = 0;

  for (iteration = 1; iteration <= max_iter; ++iteration) {
    double max_change = 0.0;
    for (int i = 1; i < nx - 1; ++i) {
      for (int j = 1; j < nz - 1; ++j) {
        const double dtdx =
          (temperature(j, i + 1) - temperature(j, i - 1)) / (2.0 * dx);
        const double rhs = -rayleigh * dtdx;
        const double candidate = (
          (psi(j, i + 1) + psi(j, i - 1)) * inv_dx2 +
          (psi(j + 1, i) + psi(j - 1, i)) * inv_dz2 - rhs
        ) / denominator;
        const double updated = psi(j, i) + omega * (candidate - psi(j, i));
        max_change = std::max(max_change, std::abs(updated - psi(j, i)));
        psi(j, i) = updated;
      }
    }
    if (max_change < tolerance) {
      converged = true;
      break;
    }
  }

  return PoissonResult{std::min(iteration, max_iter), converged};
}

void calculate_velocity(
    const NumericMatrix& psi,
    NumericMatrix& u,
    NumericMatrix& w,
    const double dx,
    const double dz) {
  const int nz = psi.nrow();
  const int nx = psi.ncol();
  std::fill(u.begin(), u.end(), 0.0);
  std::fill(w.begin(), w.end(), 0.0);

  for (int i = 1; i < nx - 1; ++i) {
    for (int j = 1; j < nz - 1; ++j) {
      u(j, i) = (psi(j + 1, i) - psi(j - 1, i)) / (2.0 * dz);
      w(j, i) = -(psi(j, i + 1) - psi(j, i - 1)) / (2.0 * dx);
    }
  }
}

double stable_step(
    const NumericMatrix& u,
    const NumericMatrix& w,
    const double dx,
    const double dz,
    const double diffusivity,
    const double cooling,
    const double smoothing,
    const double safety) {
  double limit = std::numeric_limits<double>::infinity();
  if (diffusivity > 0.0) {
    limit = std::min(
      limit,
      safety * 0.5 /
        (diffusivity * (1.0 / (dx * dx) + 1.0 / (dz * dz)))
    );
  }

  double max_u = 0.0;
  double max_w = 0.0;
  for (R_xlen_t k = 0; k < u.size(); ++k) {
    max_u = std::max(max_u, std::abs(u[k]));
    max_w = std::max(max_w, std::abs(w[k]));
  }
  const double advective_rate = max_u / dx + max_w / dz;
  if (advective_rate > 0.0) {
    limit = std::min(limit, safety / advective_rate);
  }
  if (cooling > 0.0) {
    limit = std::min(limit, safety / cooling);
  }
  if (smoothing > 0.0) {
    limit = std::min(limit, safety * 0.5 * dx * dx / smoothing);
  }
  return limit;
}

void update_temperature(
    NumericMatrix& temperature,
    const NumericMatrix& u,
    const NumericMatrix& w,
    const double dt,
    const double dx,
    const double dz,
    const double diffusivity,
    const double cooling,
    const double bottom_temperature,
    const double top_temperature) {
  const int nz = temperature.nrow();
  const int nx = temperature.ncol();
  const double inv_dx2 = 1.0 / (dx * dx);
  const double inv_dz2 = 1.0 / (dz * dz);
  NumericMatrix next = clone(temperature);

  for (int i = 1; i < nx - 1; ++i) {
    for (int j = 1; j < nz - 1; ++j) {
      const double dtdx = u(j, i) >= 0.0
        ? (temperature(j, i) - temperature(j, i - 1)) / dx
        : (temperature(j, i + 1) - temperature(j, i)) / dx;
      const double dtdz = w(j, i) >= 0.0
        ? (temperature(j, i) - temperature(j - 1, i)) / dz
        : (temperature(j + 1, i) - temperature(j, i)) / dz;
      const double laplacian =
        (temperature(j, i + 1) - 2.0 * temperature(j, i) + temperature(j, i - 1)) * inv_dx2 +
        (temperature(j + 1, i) - 2.0 * temperature(j, i) + temperature(j - 1, i)) * inv_dz2;
      next(j, i) = temperature(j, i) + dt * (
        diffusivity * laplacian - u(j, i) * dtdx - w(j, i) * dtdz
      );
    }

    const int top = nz - 1;
    const double top_laplacian =
      (temperature(top, i + 1) - 2.0 * temperature(top, i) + temperature(top, i - 1)) * inv_dx2 +
      2.0 * (temperature(top - 1, i) - temperature(top, i)) * inv_dz2;
    next(top, i) = temperature(top, i) + dt * (
      diffusivity * top_laplacian - cooling * (temperature(top, i) - top_temperature)
    );
  }

  for (int j = 0; j < nz; ++j) {
    next(j, 0) = next(j, 1);
    next(j, nx - 1) = next(j, nx - 2);
  }
  for (int i = 0; i < nx; ++i) {
    next(0, i) = bottom_temperature;
  }
  temperature = next;
}

void update_elevation(
    NumericVector& elevation,
    const NumericMatrix& temperature,
    const NumericMatrix& w,
    const double dt,
    const double dx,
    const int depth_cells,
    const double uplift_rate,
    const double thermal_uplift_rate,
    const double smoothing,
    const double erosion) {
  const int nz = temperature.nrow();
  const int nx = temperature.ncol();
  const int first_row = nz - 1 - depth_cells;
  NumericVector vertical(nx);
  NumericVector thermal(nx);

  double mean_thermal = 0.0;
  for (int i = 0; i < nx; ++i) {
    for (int j = first_row; j < nz - 1; ++j) {
      vertical[i] += w(j, i);
      thermal[i] += temperature(j, i);
    }
    vertical[i] /= depth_cells;
    thermal[i] /= depth_cells;
    mean_thermal += thermal[i];
  }
  mean_thermal /= nx;

  NumericVector next = clone(elevation);
  for (int i = 1; i < nx - 1; ++i) {
    const double laplacian =
      (elevation[i + 1] - 2.0 * elevation[i] + elevation[i - 1]) / (dx * dx);
    const double change =
      uplift_rate * vertical[i] +
      thermal_uplift_rate * (thermal[i] - mean_thermal) +
      smoothing * laplacian -
      erosion * std::max(elevation[i], 0.0);
    next[i] = elevation[i] + dt * change;
  }
  next[0] = next[1];
  next[nx - 1] = next[nx - 2];
  elevation = next;
}

void ensure_finite(const NumericMatrix& field, const char* name) {
  for (R_xlen_t k = 0; k < field.size(); ++k) {
    if (!std::isfinite(field[k])) {
      stop("Non-finite values developed in %s.", name);
    }
  }
}

} // namespace

// [[Rcpp::export]]
List cpp_mantle_simulation(
    NumericMatrix temperature,
    NumericVector elevation,
    const double dx,
    const double dz,
    const List params,
    const IntegerVector save_steps) {
  const int nz = temperature.nrow();
  const int nx = temperature.ncol();
  const int n_saved = save_steps.size();
  const int n_steps = save_steps[n_saved - 1];

  const double diffusivity = as<double>(params["thermal_diffusivity"]);
  const double rayleigh = as<double>(params["rayleigh"]);
  const double cooling = as<double>(params["surface_cooling"]);
  const double bottom_temperature = as<double>(params["bottom_temperature"]);
  const double top_temperature = as<double>(params["top_temperature"]);
  const double outer_dt = as<double>(params["time_step"]);
  const double poisson_tolerance = as<double>(params["poisson_tolerance"]);
  const int poisson_max_iter = as<int>(params["poisson_max_iter"]);
  const double sor_omega = as<double>(params["sor_omega"]);
  const double cfl_safety = as<double>(params["cfl_safety"]);
  const int max_substeps = as<int>(params["max_substeps"]);
  const double uplift_rate = as<double>(params["uplift_rate"]);
  const double thermal_uplift_rate = as<double>(params["thermal_uplift_rate"]);
  const double smoothing = as<double>(params["elevation_smoothing"]);
  const double erosion = as<double>(params["erosion_rate"]);
  const int depth_cells = as<int>(params["elevation_depth_cells"]);

  NumericVector temperature_history(static_cast<R_xlen_t>(nz) * nx * n_saved);
  temperature_history.attr("dim") = IntegerVector::create(nz, nx, n_saved);
  NumericMatrix elevation_history(n_saved, nx);
  NumericMatrix psi(nz, nx);
  NumericMatrix u(nz, nx);
  NumericMatrix w(nz, nx);
  IntegerVector substeps_per_step(n_steps);

  int total_substeps = 0;
  int max_substeps_used = 0;
  int poisson_failures = 0;
  int max_poisson_iterations = 0;
  std::vector<int> poisson_iterations;
  double max_abs_velocity = 0.0;
  double min_temperature = R_PosInf;
  double max_temperature = R_NegInf;

  auto record_state = [&](const int snapshot) {
    for (int i = 0; i < nx; ++i) {
      elevation_history(snapshot, i) = elevation[i];
      for (int j = 0; j < nz; ++j) {
        const R_xlen_t index =
          j + static_cast<R_xlen_t>(nz) * i +
          static_cast<R_xlen_t>(nz) * nx * snapshot;
        temperature_history[index] = temperature(j, i);
      }
    }
  };

  for (R_xlen_t k = 0; k < temperature.size(); ++k) {
    min_temperature = std::min(min_temperature, temperature[k]);
    max_temperature = std::max(max_temperature, temperature[k]);
  }
  elevation[0] = elevation[1];
  elevation[nx - 1] = elevation[nx - 2];
  record_state(0);

  int next_snapshot = 1;
  for (int step = 1; step <= n_steps; ++step) {
    checkUserInterrupt();
    double remaining = outer_dt;
    int step_substeps = 0;

    while (remaining > outer_dt * 1e-12) {
      const PoissonResult poisson = solve_streamfunction(
        temperature,
        psi,
        dx,
        dz,
        rayleigh,
        poisson_tolerance,
        poisson_max_iter,
        sor_omega
      );
      max_poisson_iterations = std::max(max_poisson_iterations, poisson.iterations);
      poisson_iterations.push_back(poisson.iterations);
      if (!poisson.converged) {
        ++poisson_failures;
      }
      calculate_velocity(psi, u, w, dx, dz);

      for (R_xlen_t k = 0; k < u.size(); ++k) {
        max_abs_velocity = std::max(max_abs_velocity, std::abs(u[k]));
        max_abs_velocity = std::max(max_abs_velocity, std::abs(w[k]));
      }
      const double dt_limit = stable_step(
        u, w, dx, dz, diffusivity, cooling, smoothing, cfl_safety
      );
      const double dt = std::min(remaining, dt_limit);
      if (!std::isfinite(dt) && !std::isfinite(remaining)) {
        stop("Unable to determine a finite internal time step.");
      }
      if (dt <= 0.0) {
        stop("Stability control produced a non-positive internal time step.");
      }

      update_temperature(
        temperature,
        u,
        w,
        dt,
        dx,
        dz,
        diffusivity,
        cooling,
        bottom_temperature,
        top_temperature
      );
      update_elevation(
        elevation,
        temperature,
        w,
        dt,
        dx,
        depth_cells,
        uplift_rate,
        thermal_uplift_rate,
        smoothing,
        erosion
      );
      ensure_finite(temperature, "temperature");

      for (R_xlen_t k = 0; k < temperature.size(); ++k) {
        min_temperature = std::min(min_temperature, temperature[k]);
        max_temperature = std::max(max_temperature, temperature[k]);
      }
      remaining -= dt;
      ++step_substeps;
      ++total_substeps;
      if (step_substeps > max_substeps) {
        stop("A requested step requires more than `max_substeps` internal steps.");
      }
    }

    substeps_per_step[step - 1] = step_substeps;
    max_substeps_used = std::max(max_substeps_used, step_substeps);
    if (next_snapshot < n_saved && step == save_steps[next_snapshot]) {
      record_state(next_snapshot);
      ++next_snapshot;
    }
  }

  const PoissonResult final_poisson = solve_streamfunction(
    temperature,
    psi,
    dx,
    dz,
    rayleigh,
    poisson_tolerance,
    poisson_max_iter,
    sor_omega
  );
  max_poisson_iterations = std::max(max_poisson_iterations, final_poisson.iterations);
  poisson_iterations.push_back(final_poisson.iterations);
  if (!final_poisson.converged) {
    ++poisson_failures;
  }
  calculate_velocity(psi, u, w, dx, dz);

  return List::create(
    _["temperature"] = temperature_history,
    _["elevation"] = elevation_history,
    _["u"] = u,
    _["w"] = w,
    _["streamfunction"] = psi,
    _["diagnostics"] = List::create(
      _["substeps_per_step"] = substeps_per_step,
      _["total_substeps"] = total_substeps,
      _["max_substeps_used"] = max_substeps_used,
      _["poisson_failures"] = poisson_failures,
      _["max_poisson_iterations"] = max_poisson_iterations,
      _["poisson_iterations"] = wrap(poisson_iterations),
      _["max_abs_velocity"] = max_abs_velocity,
      _["min_temperature"] = min_temperature,
      _["max_temperature"] = max_temperature
    )
  );
}
