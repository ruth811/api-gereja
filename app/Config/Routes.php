<?php

use CodeIgniter\Router\RouteCollection;

/** @var RouteCollection $routes */
$routes->get('/', 'Home::index');

// REST API Gereja
$routes->group('api', ['namespace' => 'App\Controllers\Api'], static function ($routes) {
    $routes->get('gereja/baduta', 'GerejaController::baduta');
    $routes->post('gereja/kirim-baduta', 'GerejaController::kirimKeBaduta');
    $routes->resource('gereja', ['controller' => 'GerejaController', 'except' => 'new,edit']);
    $routes->resource('kegiatan', ['controller' => 'KegiatanController', 'except' => 'new,edit']);
});