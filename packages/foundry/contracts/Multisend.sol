//SPDX-License-Identifier: MIT
pragma solidity 0.8.26;

import { console2 } from "forge-std/console2.sol";

// Good luck!

interface IMultiSendERC20 {
  function transferFrom(
    address sender,
    address recipient,
    uint256 amount
  ) external returns (bool);
  function balanceOf(
    address account
  ) external view returns (uint256);
}

contract Multisend {
  event SuccessfulETHTransfer(
    address _sender, address payable[] _receivers, uint256[] _amounts
  );
  event SuccessfulTokenTransfer(
    address indexed _sender,
    address[] indexed _receivers,
    uint256[] _amounts,
    address _token
  );

  function sendETH(
    address payable[] memory receivers,
    uint256[] memory amounts
  ) public payable {
    // payable[] memory recipients = receivers;
    require(
      receivers.length == amounts.length,
      "Receivers and amounts length mismatch"
    );
    uint256 totalAmount = 0;

    for (uint256 i = 0; i < amounts.length; i++) {
      totalAmount += amounts[i];
    }
    require(msg.value >= totalAmount, "Not enough ETH");
    for (uint256 i = 0; i < receivers.length; i++) {
      require(amounts[i] > 0, "Amount must be greater than 0");
      (bool success,) = receivers[i].call{ value: amounts[i] }("");
      require(success, "ETH Transfer failed");
    }

    emit SuccessfulETHTransfer(msg.sender, receivers, amounts);
  }

  function sendTokens(
    address[] memory recipients,
    uint256[] memory amounts,
    address token
  ) public {
    require(
      recipients.length == amounts.length,
      "Receivers and amounts length mismatch"
    );

    uint256 totalAmount = 0;
    IMultiSendERC20 tokenContract = IMultiSendERC20(token);

    for (uint256 i = 0; i < amounts.length; i++) {
      totalAmount += amounts[i];
    }
    require(
      tokenContract.balanceOf(msg.sender) > totalAmount, "Not enough Tokens"
    );

    for (uint256 i = 0; i < recipients.length; i++) {
      require(amounts[i] > 0, "Amount must be greater than 0");
      tokenContract.transferFrom(msg.sender, recipients[i], amounts[i]);
    }

    emit SuccessfulTokenTransfer(msg.sender, recipients, amounts, token);
  }
}
