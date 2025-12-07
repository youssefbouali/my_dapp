import 'package:flutter/material.dart';
import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart';
import 'package:web_socket_channel/io.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class ContractLinking extends ChangeNotifier {
    final String _rpcUrl = "http://127.0.0.1:7545";
    final String _wsUrl = "ws://127.0.0.1:7545/";
    final String _privateKey = "0x958d3499b0519975e1baa8e660022340edc7930d0cc2ee1004dc1081eab1129a";

    late Web3Client _client;
    bool isLoading = true;
    late String _abiCode;
    late EthereumAddress _contractAddress;
    late Credentials _credentials;
    late DeployedContract _contract;
    late ContractFunction _yourName;
    late ContractFunction _setName;
    late String deployedName;

    ContractLinking() {
        initialSetup();
    }

    initialSetup() async {
        _client = Web3Client(_rpcUrl, Client(), socketConnector: () {
            return IOWebSocketChannel.connect(_wsUrl).cast<String>();
        });
        await getAbi();
        await getCredentials();
        await getDeployedContract();
    }

    Future<void> getAbi() async {
        String abiStringFile = await rootBundle.loadString("src/artifacts/HelloWorld.json");
        var jsonAbi = jsonDecode(abiStringFile);
        _abiCode = jsonEncode(jsonAbi["abi"]);
        _contractAddress = EthereumAddress.fromHex(jsonAbi["networks"]["5777"]["address"]);
    }

    Future<void> getCredentials() async {
        _credentials = await _client.credentialsFromPrivateKey(_privateKey);
    }

    Future<void> getDeployedContract() async {
        _contract = DeployedContract(ContractAbi.fromJson(_abiCode, "HelloWorld"), _contractAddress);
        _yourName = _contract.function("yourName");
        _setName = _contract.function("setName");
        getName();
    }

    getName() async {
        var currentName = await _client.call(contract: _contract, function: _yourName, params: []);
        deployedName = currentName[0];
        isLoading = false;
        notifyListeners();
    }

    setName(String nameToSet) async {
        isLoading = true;
        notifyListeners();
        
        // Use high gas values to work with Ganache MERGE mode
        // 1000 Gwei should be more than enough for local testing
        final maxFee = EtherAmount.fromBigInt(EtherUnit.gwei, BigInt.from(1000));
        final maxPriority = EtherAmount.fromBigInt(EtherUnit.gwei, BigInt.from(1000));
        
        await _client.sendTransaction(
            _credentials, 
            Transaction.callContract(
                contract: _contract, 
                function: _setName, 
                parameters: [nameToSet],
                maxFeePerGas: maxFee,
                maxPriorityFeePerGas: maxPriority
            ),
            chainId: 1337
        );
        getName();
    }
}