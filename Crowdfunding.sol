// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./StatisticsManager.sol";

/**
 * @title Crowdfunding
 * @dev Модульная децентрализованная краудфандинг платформа
 * @notice Главный контракт, объединяющий всю функциональность
 */
contract Crowdfunding is StatisticsManager {
    // Все функции унаследованы от родительских контрактов
    // Этот контракт служит точкой входа для деплоя
    
    constructor() {
        // Инициализация если нужна
    }
}